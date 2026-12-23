import 'package:flutter_test/flutter_test.dart';
import 'package:nut_sort/features/gameplay/domain/entities/puzzle_state.dart';
import 'package:nut_sort/features/gameplay/domain/services/puzzle_engine.dart';
import 'package:nut_sort/features/gameplay/domain/services/puzzle_solver.dart';

import '../helpers/boards.dart';

void main() {
  const engine = PuzzleEngine();
  const solver = PuzzleSolver();

  void expectSolves(PuzzleState start, SolveResult result) {
    expect(result.status, SolveStatus.solved);
    var s = start;
    for (final m in result.moves) {
      final next = engine.moveNuts(s, m.sourceBoltId, m.destinationBoltId);
      expect(next, isNot(same(s)), reason: 'illegal move $m');
      s = next;
    }
    expect(s.isCompleted, isTrue);
  }

  for (final strategy in SolveStrategy.values) {
    test('${strategy.name} returns a playable solution', () {
      final s = board(['0120', '1201', '2012', '', '']);
      expectSolves(s, solver.solve(s, strategy: strategy));
    });
  }

  test('A* with weight 1 is as short as breadth-first', () {
    final s = board(['0101', '1010', '', '']);
    final bfs = solver.solve(s, strategy: SolveStrategy.bfs);
    final aStar = solver.solve(s, weight: 1);
    expect(aStar.moves.length, bfs.moves.length);
  });

  test('proves a dead end unsolvable', () {
    final s = board(['01', '10'], cap: 2);
    expect(solver.solve(s).status, SolveStatus.unsolvable);
  });

  test('admits when the budget runs out', () {
    final s = board(['0120', '1201', '2012', '', '']);
    expect(solver.solve(s, maxNodes: 2).status, SolveStatus.unknown);
  });

  test('respects locked bolts', () {
    // Solvable only with the third bolt, which opens after one colour.
    final open = customBoard([
      bolt(0, '010', cap: 3),
      bolt(1, '101', cap: 3, firstNut: 10),
      bolt(2, '', cap: 3),
    ]);
    final locked = customBoard([
      bolt(0, '010', cap: 3),
      bolt(1, '101', cap: 3, firstNut: 10),
      bolt(2, '', cap: 3, unlockAt: 1),
    ]);
    expect(solver.solve(open).isSolved, isTrue);
    expect(solver.solve(locked).status, SolveStatus.unsolvable);
  });
}
