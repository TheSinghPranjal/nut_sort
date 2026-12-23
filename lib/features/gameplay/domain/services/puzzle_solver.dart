import 'dart:collection';

import '../entities/bolt.dart';
import '../entities/move.dart';
import '../entities/puzzle_state.dart';

enum SolveStatus {
  /// A complete solution was found.
  solved,

  /// The whole search space was explored: no solution exists.
  unsolvable,

  /// The node budget ran out before an answer was found.
  unknown,
}

enum SolveStrategy {
  /// Breadth-first: shortest solution, small boards only.
  bfs,

  /// Depth-first with memoisation: any solution, fast.
  dfs,

  /// Weighted A*: near-shortest solution, works for large boards.
  aStar,
}

class SolveResult {
  const SolveResult(this.status, this.moves, this.exploredNodes);

  final SolveStatus status;

  /// One entry per move of a whole run, in bolt ids. Empty unless [status] is
  /// solved.
  final List<MoveOption> moves;
  final int exploredNodes;

  bool get isSolved => status == SolveStatus.solved;
}

/// Finds solutions for any board the engine can produce, including tall bolts,
/// locked bolts and frozen nuts. Like the engine, a move always carries the
/// whole matching run that fits. Move limits and mystery covers are ignored; a
/// cover only means the same move has to be repeated (PuzzleEngine.playSolution).
///
/// Nuts are packed one byte each into an int per bolt (native 64-bit ints), and
/// visited states are keyed independently of bolt order.
class PuzzleSolver {
  const PuzzleSolver();

  SolveResult solve(
    PuzzleState state, {
    SolveStrategy strategy = SolveStrategy.aStar,
    int maxNodes = 200000,
    double weight = 2,
  }) => solveBolts(
    state.bolts,
    strategy: strategy,
    maxNodes: maxNodes,
    weight: weight,
  );

  SolveResult solveBolts(
    List<Bolt> bolts, {
    SolveStrategy strategy = SolveStrategy.aStar,
    int maxNodes = 200000,
    double weight = 2,
  }) => _Search(bolts, strategy, maxNodes, weight).run();
}

class _Node {
  _Node(this.nuts, this.heights, this.done, this.cost, this.parent, this.move);

  /// Packed nuts per bolt; byte 0 is the bottom nut: (unlockAt << 4) | colour+1.
  final List<int> nuts;
  final List<int> heights;

  /// Highest number of finished colours reached so far (decides locks).
  final int done;
  final int cost;
  final _Node? parent;

  /// from | to << 8
  final int move;
}

class _Search {
  _Search(List<Bolt> bolts, this.strategy, this.maxNodes, double weight)
    : ids = [for (final b in bolts) b.id],
      caps = [for (final b in bolts) b.capacity],
      locks = [for (final b in bolts) b.isLocked ? b.unlockAt : 0],
      _weight = strategy == SolveStrategy.aStar ? weight : 0 {
    final nuts = <int>[], heights = <int>[];
    for (final b in bolts) {
      assert(b.capacity <= 6, 'the solver packs at most 6 nuts per bolt');
      var packed = 0;
      for (var i = 0; i < b.nuts.length; i++) {
        final n = b.nuts[i];
        final byte = (n.isLocked ? n.unlockAt << 4 : 0) | (n.colorId + 1);
        packed |= byte << (8 * i);
        totals[n.colorId + 1]++;
      }
      nuts.add(packed);
      heights.add(b.nuts.length);
    }
    root = _Node(nuts, heights, _completed(nuts, heights), 0, null, 0);
  }

  final List<int> ids;
  final List<int> caps;
  final List<int> locks;
  final SolveStrategy strategy;
  final int maxNodes;
  final double _weight;
  final List<int> totals = List.filled(17, 0);
  late final _Node root;

  SolveResult run() {
    final best = <String, int>{_key(root): 0};
    final frontier = _Frontier(lifo: strategy != SolveStrategy.bfs)
      ..add(_priority(root), root);
    var explored = 0;
    while (frontier.isNotEmpty) {
      final node = frontier.removeFirst();
      if (strategy == SolveStrategy.aStar && best[_key(node)]! < node.cost) {
        continue;
      }
      explored++;
      if (_remaining(node.nuts, node.heights) == 0) {
        return SolveResult(SolveStatus.solved, _path(node), explored);
      }
      if (explored >= maxNodes) {
        return SolveResult(SolveStatus.unknown, const [], explored);
      }
      for (final next in _expand(node)) {
        final key = _key(next);
        final known = best[key];
        if (known != null &&
            (strategy != SolveStrategy.aStar || known <= next.cost)) {
          continue;
        }
        best[key] = next.cost;
        frontier.add(_priority(next), next);
      }
    }
    return SolveResult(SolveStatus.unsolvable, const [], explored);
  }

  int _priority(_Node n) => switch (strategy) {
    SolveStrategy.bfs => n.cost,
    SolveStrategy.dfs => 0,
    SolveStrategy.aStar =>
      n.cost + (_weight * _remaining(n.nuts, n.heights)).round(),
  };

  List<_Node> _expand(_Node n) {
    final out = <_Node>[];
    final count = caps.length;
    for (var from = 0; from < count; from++) {
      final h = n.heights[from];
      if (h == 0 || locks[from] > n.done) continue;
      final src = n.nuts[from];
      final top = (src >> (8 * (h - 1))) & 0xFF;
      if (_frozen(top, n.done)) continue;
      final color = top & 15;
      var run = 1;
      while (run < h) {
        final below = (src >> (8 * (h - 1 - run))) & 0xFF;
        if (below & 15 != color || _frozen(below, n.done)) break;
        run++;
      }
      final uniform = _bottomRun(src, h) == h;
      final triedEmpty = <int>{};
      for (var to = 0; to < count; to++) {
        if (to == from || locks[to] > n.done) continue;
        final th = n.heights[to];
        final room = caps[to] - th;
        if (room == 0) continue;
        if (th == 0) {
          // Equal empty bolts are interchangeable, and moving a uniform stack
          // between equal bolts changes nothing.
          if (!triedEmpty.add(caps[to])) continue;
          if (uniform && caps[to] == caps[from] && run == h) {
            continue;
          }
        } else if ((n.nuts[to] >> (8 * (th - 1))) & 15 != color) {
          continue;
        }
        final k = run < room ? run : room;
        final nuts = List<int>.of(n.nuts), heights = List<int>.of(n.heights);
        for (var i = 0; i < k; i++) {
          final hh = heights[from] - 1;
          nuts[from] &= ~(0xFF << (8 * hh));
          heights[from] = hh;
          nuts[to] |= color << (8 * heights[to]);
          heights[to]++;
        }
        final completed = _completed(nuts, heights);
        out.add(
          _Node(
            nuts,
            heights,
            completed > n.done ? completed : n.done,
            n.cost + 1,
            n,
            from | to << 8,
          ),
        );
      }
    }
    return out;
  }

  static bool _frozen(int nut, int done) => (nut >> 4) > done;

  static int _bottomRun(int packed, int height) {
    if (height == 0) return 0;
    final c = packed & 15;
    var run = 1;
    while (run < height && (packed >> (8 * run)) & 15 == c) {
      run++;
    }
    return run;
  }

  int _completed(List<int> nuts, List<int> heights) {
    var done = 0;
    for (var i = 0; i < nuts.length; i++) {
      final h = heights[i];
      if (h > 0 && totals[nuts[i] & 15] == h && _bottomRun(nuts[i], h) == h) {
        done++;
      }
    }
    return done;
  }

  /// Lower bound on the moves still needed: a move joins at most one run to
  /// another, and only one bottom run per colour can stay where it is. Zero
  /// exactly when the puzzle is solved.
  int _remaining(List<int> nuts, List<int> heights) {
    var kept = 0, runs = 0;
    for (var i = 0; i < nuts.length; i++) {
      var previous = 0;
      for (var k = 0; k < heights[i]; k++) {
        final c = (nuts[i] >> (8 * k)) & 15;
        if (c != previous) runs++;
        previous = c;
      }
      final bottom = 1 << (nuts[i] & 15);
      if (heights[i] > 0 && kept & bottom == 0) {
        kept |= bottom;
        runs--;
      }
    }
    return runs;
  }

  String _key(_Node n) {
    final parts = List<int>.generate(caps.length, (i) {
      final lock = locks[i] > n.done ? locks[i] : 0;
      return n.nuts[i] | caps[i] << 48 | lock << 52;
    })..sort();
    final codes = List<int>.filled(parts.length * 4 + 1, 0);
    for (var i = 0; i < parts.length; i++) {
      final p = parts[i];
      codes[i * 4] = p & 0xFFFF;
      codes[i * 4 + 1] = (p >> 16) & 0xFFFF;
      codes[i * 4 + 2] = (p >> 32) & 0xFFFF;
      codes[i * 4 + 3] = (p >> 48) & 0xFFFF;
    }
    codes[parts.length * 4] = n.done;
    return String.fromCharCodes(codes);
  }

  List<MoveOption> _path(_Node goal) {
    final steps = <int>[];
    var node = goal;
    for (var p = node.parent; p != null; p = node.parent) {
      steps.add(node.move);
      node = p;
    }
    return [
      for (final m in steps.reversed)
        MoveOption(ids[m & 0xFF], ids[(m >> 8) & 0xFF]),
    ];
  }
}

/// Bucket queue keyed by small integer priorities. Within a bucket it is
/// last-in-first-out for A* / DFS and first-in-first-out for BFS.
class _Frontier {
  _Frontier({required this.lifo});

  final bool lifo;
  final _buckets = SplayTreeMap<int, ListQueue<_Node>>();

  bool get isNotEmpty => _buckets.isNotEmpty;

  void add(int priority, _Node node) =>
      (_buckets[priority] ??= ListQueue()).add(node);

  _Node removeFirst() {
    final key = _buckets.firstKey()!;
    final bucket = _buckets[key]!;
    final node = lifo ? bucket.removeLast() : bucket.removeFirst();
    if (bucket.isEmpty) _buckets.remove(key);
    return node;
  }
}
