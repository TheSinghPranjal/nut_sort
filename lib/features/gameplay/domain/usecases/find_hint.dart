import '../../../../core/constants/game_constants.dart';
import '../entities/bolt.dart';
import '../entities/move.dart';
import '../services/puzzle_solver.dart';

class HintResult {
  const HintResult(this.status, this.move);

  final SolveStatus status;

  /// First move of a complete solution, or null when none was found.
  final MoveOption? move;
}

/// Suggests the next move of a real solution from the current board. Top-level
/// so it can be sent to a background isolate.
HintResult findHint(List<Bolt> bolts) {
  final result = const PuzzleSolver().solveBolts(
    bolts,
    maxNodes: GameConstants.hintSolverNodes,
  );
  return HintResult(
    result.status,
    result.moves.isEmpty ? null : result.moves.first,
  );
}
