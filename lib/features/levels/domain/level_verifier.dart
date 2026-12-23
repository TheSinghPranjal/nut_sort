import '../../gameplay/domain/entities/puzzle_state.dart';
import '../../gameplay/domain/services/puzzle_engine.dart';
import '../../gameplay/domain/services/puzzle_solver.dart';
import 'level_config.dart';

class LevelReport {
  const LevelReport(this.level, this.problems, this.solve);

  final LevelConfig level;
  final List<String> problems;
  final SolveResult solve;

  bool get isValid => problems.isEmpty;
}

/// Checks that a stored level is well-formed and winnable. Used by the
/// verification tool and by the test suite.
class LevelVerifier {
  const LevelVerifier({
    this.engine = const PuzzleEngine(),
    this.solver = const PuzzleSolver(),
  });

  final PuzzleEngine engine;
  final PuzzleSolver solver;

  PuzzleState start(LevelConfig l) =>
      engine.start(levelId: l.id, bolts: l.bolts, rules: l.rules);

  LevelReport verify(LevelConfig level) {
    final problems = <String>[];
    final state = start(level);
    final counts = engine.validator.colorCounts(level.bolts);

    for (final b in level.bolts) {
      if (b.nuts.length > b.capacity) problems.add('bolt ${b.id} overfilled');
    }
    final capacities = level.bolts.map((b) => b.capacity).toList();
    for (final e in counts.entries) {
      if (!capacities.contains(e.value)) {
        problems.add('colour ${e.key} has ${e.value} nuts, fits no bolt');
      }
    }
    final ids = [for (final b in level.bolts) ...b.nuts.map((n) => n.id)];
    if (ids.toSet().length != ids.length) problems.add('duplicate nut ids');
    if (level.emptyBoltCount < 1) problems.add('no empty bolt');
    if (engine.validator.isSolved(state.bolts)) problems.add('already solved');
    final limit = level.rules.moveLimit;
    if (limit != null && limit < level.parMoves) {
      problems.add('move limit $limit is below the solution length');
    }

    // 1. Replay the stored solution through the real engine, limit included.
    var s = state;
    for (final m in level.solution) {
      final next = engine.moveNuts(s, m.sourceBoltId, m.destinationBoltId);
      if (identical(next, s)) {
        problems.add('stored solution has illegal move $m');
        break;
      }
      s = next;
    }
    if (!s.isCompleted) problems.add('stored solution does not finish');
    final end = [
      for (final b in s.bolts) [for (final n in b.nuts) n.colorId].join(','),
    ].join('|');
    final expected = level.solvedStacks.map((x) => x.join(',')).join('|');
    if (end != expected) problems.add('solved state differs from expected');

    // 2. Solve again from scratch, independently of the stored solution.
    final solve = solver.solve(state);
    if (!solve.isSolved) problems.add('solver result: ${solve.status.name}');
    return LevelReport(level, problems, solve);
  }
}
