import '../../../levels/domain/level_config.dart';
import '../entities/puzzle_state.dart';

/// Walks a new player through level 1 by pointing at the next bolt to tap.
class TutorialGuide {
  const TutorialGuide();

  static const guidedLevel = 1;

  /// The bolt to tap now, or null when guidance does not apply (wrong level,
  /// finished, or the player went their own way).
  int? nextTap(LevelConfig level, PuzzleState s) {
    if (level.id != guidedLevel || s.isCompleted) return null;
    final step = s.undoHistory.length;
    if (step >= level.solution.length) return null;
    for (var i = 0; i < step; i++) {
      if (s.undoHistory[i].sourceBoltId != level.solution[i].sourceBoltId ||
          s.undoHistory[i].destinationBoltId !=
              level.solution[i].destinationBoltId) {
        return null;
      }
    }
    final move = level.solution[step];
    return s.selectedBoltId == move.sourceBoltId
        ? move.destinationBoltId
        : move.sourceBoltId;
  }
}
