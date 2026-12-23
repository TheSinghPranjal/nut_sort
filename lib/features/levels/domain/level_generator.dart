import 'dart:math';

import '../../gameplay/domain/entities/bolt.dart';
import '../../gameplay/domain/entities/nut.dart';
import '../../gameplay/domain/entities/puzzle_rules.dart';
import '../../gameplay/domain/entities/puzzle_state.dart';
import '../../gameplay/domain/services/puzzle_engine.dart';
import '../../gameplay/domain/services/puzzle_solver.dart';
import 'level_config.dart';

/// How the solved board is mixed up. Either way the solver has the last word.
enum ScrambleStyle {
  /// Reversed legal moves from the solved board. Solvable by construction, but
  /// keeps some same-colour runs: ideal for gentle early levels.
  reverseMoves,

  /// Redistributes the solved nuts over the same bolts for fully mixed stacks.
  /// Arrangements the solver cannot prove are thrown away.
  deal,
}

/// What the generator should build.
class LevelBlueprint {
  const LevelBlueprint({
    required this.id,
    required this.difficulty,
    required this.colors,
    required this.emptyBolts,
    this.capacity = 4,
    this.tallColors = 0,
    this.tallCapacity = 5,
    this.lockedBoltAt = 0,
    this.frozenNuts = 0,
    this.mysteryRatio = 0,
    this.revealRule = MysteryRevealRule.onTop,
    this.moveSlack,
    this.isChallenge = false,
    this.minPar = 3,
    this.maxPar = 200,
    this.style = ScrambleStyle.deal,
  });

  final int id;
  final Difficulty difficulty;
  final int colors;

  /// Empty bolts, including the locked one when [lockedBoltAt] > 0.
  final int emptyBolts;
  final int capacity;

  /// How many colours have [tallCapacity] nuts and a matching tall bolt.
  final int tallColors;
  final int tallCapacity;

  /// Finished colours needed to unlock the last empty bolt (0 = not locked).
  final int lockedBoltAt;
  final int frozenNuts;

  /// Share of covered nuts that start hidden.
  final double mysteryRatio;
  final MysteryRevealRule revealRule;

  /// Move limit as a multiple of the solution length (null = unlimited).
  final double? moveSlack;
  final bool isChallenge;

  /// Allowed work in the solution, counted in single nuts carried.
  final int minPar;
  final int maxPar;
  final ScrambleStyle style;

  int get bolts => colors + emptyBolts;
}

/// Builds levels by scrambling a solved board (see [ScrambleStyle]), layering
/// special mechanics on top, and keeping only boards for which PuzzleSolver
/// finds a solution that also replays to completion in PuzzleEngine.
class LevelGenerator {
  LevelGenerator(int seed) : _random = Random(seed);

  /// Most distinguishable colours first, so small levels never mix look-alikes.
  static const _palette = [0, 4, 2, 3, 7, 1, 5, 6, 8];

  final Random _random;
  static const _engine = PuzzleEngine();
  static const _solver = PuzzleSolver();

  /// Returns a verified level, or null when this attempt was rejected.
  LevelConfig? tryGenerate(
    LevelBlueprint p, {
    Set<String> existing = const {},
    int maxSolverNodes = 60000,
  }) {
    final stacks = switch (p.style) {
      ScrambleStyle.reverseMoves => _scramble(p),
      ScrambleStyle.deal => _deal(p),
    };
    if (stacks == null) return null;
    final bolts = _decorate(p, stacks);
    if (existing.contains(canonicalKey(bolts))) return null;

    final rules = PuzzleRules(revealRule: p.revealRule);
    final start = _engine.start(levelId: p.id, bolts: bolts, rules: rules);
    if (_engine.validator.isSolved(start.bolts)) return null;
    if (_engine.validator.completedColorCount(start.bolts) > 0) return null;
    final result = _solver.solve(start, maxNodes: maxSolverNodes);
    if (!result.isSolved) return null;
    final end = _engine.playSolution(start, result.moves);
    if (!end.isCompleted) return null;
    final carried = end.undoHistory.fold(0, (n, m) => n + m.movedNutIds.length);
    if (carried < p.minPar || carried > p.maxPar) return null;
    return _finished(p, bolts, end);
  }

  /// Solves an existing arrangement again under the current rules, or returns
  /// null when no solution is found.
  static LevelConfig? resolve(LevelBlueprint p, List<Bolt> bolts) {
    final start = _engine.start(
      levelId: p.id,
      bolts: bolts,
      rules: PuzzleRules(revealRule: p.revealRule),
    );
    final result = _solver.solve(start);
    final end = _engine.playSolution(start, result.moves);
    return end.isCompleted ? _finished(p, bolts, end) : null;
  }

  static LevelConfig _finished(
    LevelBlueprint p,
    List<Bolt> bolts,
    PuzzleState end,
  ) {
    final solution = _engine.history.toOptions(end.undoHistory);
    return LevelConfig(
      id: p.id,
      difficulty: p.difficulty,
      isChallenge: p.isChallenge,
      rules: PuzzleRules(
        revealRule: p.revealRule,
        moveLimit: p.moveSlack == null
            ? null
            : (solution.length * p.moveSlack!).ceil(),
      ),
      bolts: bolts,
      solution: solution,
      solvedStacks: [
        for (final b in end.bolts) [for (final n in b.nuts) n.colorId],
      ],
    );
  }

  /// Walks backwards from the solved board. A nut may be taken off a bolt only
  /// when putting it back there would be a legal forward move.
  List<List<int>>? _scramble(LevelBlueprint p) {
    final caps = _capacities(p);
    final stacks = [
      for (var i = 0; i < caps.length; i++)
        i < p.colors ? List.filled(caps[i], i, growable: true) : <int>[],
    ];
    final maxSteps = 60 * p.colors;
    List<List<int>>? best;
    var bestScore = -1;
    var last = -1;
    for (var step = 0; step < maxSteps; step++) {
      final options = <(int, int, double)>[];
      for (var from = 0; from < stacks.length; from++) {
        final s = stacks[from];
        if (s.isEmpty) continue;
        if (s.length > 1 && s[s.length - 2] != s.last) continue;
        for (var to = 0; to < stacks.length; to++) {
          final t = stacks[to];
          if (to == from || t.length >= caps[to]) continue;
          if (from == last && t.isNotEmpty && t.last == s.last) continue;
          var w = 1.0;
          if (t.isNotEmpty && t.last != s.last) w = 6; // mixes colours
          if (to >= p.colors) w *= 0.5; // keep storage bolts clear
          if (from >= p.colors) w *= 3;
          options.add((from, to, w));
        }
      }
      if (options.isEmpty) break;
      var pick =
          _random.nextDouble() * options.fold(0.0, (sum, o) => sum + o.$3);
      var chosen = options.last;
      for (final o in options) {
        pick -= o.$3;
        if (pick <= 0) {
          chosen = o;
          break;
        }
      }
      stacks[chosen.$2].add(stacks[chosen.$1].removeLast());
      last = chosen.$2;

      final storageClear = stacks.skip(p.colors).every((s) => s.isEmpty);
      if (!storageClear) continue;
      final score = _mixing(stacks);
      if (score > bestScore) {
        bestScore = score;
        best = [for (final s in stacks) List.of(s)];
      }
    }
    return best;
  }

  List<List<int>> _deal(LevelBlueprint p) {
    final caps = _capacities(p);
    final nuts = [for (var i = 0; i < p.colors; i++) ...List.filled(caps[i], i)]
      ..shuffle(_random);
    var next = 0;
    return [
      for (var i = 0; i < caps.length; i++)
        i < p.colors ? nuts.sublist(next, next += caps[i]) : <int>[],
    ];
  }

  List<int> _capacities(LevelBlueprint p) => [
    for (var i = 0; i < p.colors; i++)
      i < p.tallColors ? p.tallCapacity : p.capacity,
    for (var i = 0; i < p.emptyBolts; i++) p.capacity,
  ];

  static int _mixing(List<List<int>> stacks) {
    var score = 0;
    for (final s in stacks) {
      for (var i = 1; i < s.length; i++) {
        if (s[i] != s[i - 1]) score++;
      }
    }
    return score;
  }

  /// Shuffles bolt order and colours, then adds the special mechanics.
  List<Bolt> _decorate(LevelBlueprint p, List<List<int>> stacks) {
    final caps = _capacities(p);
    final palette = _palette.take(max(5, p.colors)).toList()..shuffle(_random);
    final filled = List.generate(p.colors, (i) => i)..shuffle(_random);
    final order = [...filled, for (var i = p.colors; i < caps.length; i++) i];

    final frozenCells = <(int, int)>{};
    final candidates = [
      for (final i in filled)
        for (var k = 0; k < stacks[i].length; k++) (i, k),
    ]..shuffle(_random);
    frozenCells.addAll(candidates.take(p.frozenNuts));

    final covered = [
      for (final i in filled)
        for (var k = 0; k < stacks[i].length - 1; k++)
          if (!frozenCells.contains((i, k))) (i, k),
    ]..shuffle(_random);
    final hidden = covered
        .take((covered.length * p.mysteryRatio).round())
        .toSet();

    var nutId = 0;
    return List.unmodifiable([
      for (var i = 0; i < order.length; i++)
        Bolt(
          id: i,
          capacity: caps[order[i]],
          unlockAt: i == order.length - 1 ? p.lockedBoltAt : 0,
          nuts: List.unmodifiable([
            for (var k = 0; k < stacks[order[i]].length; k++)
              Nut(
                id: nutId++,
                colorId: palette[stacks[order[i]][k]],
                isMystery: hidden.contains((order[i], k)),
                unlockAt: frozenCells.contains((order[i], k))
                    ? 1 + _random.nextInt(2)
                    : 0,
              ),
          ]),
        ),
    ]);
  }

  /// Identifies an arrangement regardless of bolt order and of which actual
  /// colours are used, so recoloured copies count as duplicates.
  static String canonicalKey(List<Bolt> bolts) {
    String shape(Bolt b) {
      final seen = <int, int>{};
      return '${b.capacity}/${b.unlockAt}:'
          '${b.nuts.map((n) => seen.putIfAbsent(n.colorId, () => seen.length)).join()}';
    }

    // Order by colour-independent shape, then refine by how colours are shared.
    final counts = <int, List<String>>{};
    for (final b in bolts) {
      for (var i = 0; i < b.nuts.length; i++) {
        (counts[b.nuts[i].colorId] ??= []).add('${shape(b)}@$i');
      }
    }
    final colorTag = {
      for (final e in counts.entries) e.key: (e.value..sort()).join(';'),
    };
    final lines = [
      for (final b in bolts)
        '${shape(b)}=${b.nuts.map((n) => colorTag[n.colorId]).join('+')}',
    ]..sort();
    return lines.join('|');
  }
}
