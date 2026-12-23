import '../../levels/domain/level_config.dart';
import '../../levels/domain/level_manager.dart';
import '../../levels/domain/level_progress.dart';

/// What the home screen says about the player's campaign.
class HomeSummary {
  const HomeSummary({
    required this.level,
    required this.completed,
    required this.total,
    required this.isFirstVisit,
  });

  factory HomeSummary.from(LevelProgress progress, LevelManager levels) {
    final id = progress.lastPlayedLevel.clamp(1, progress.unlockedLevel);
    return HomeSummary(
      level: levels.level(id),
      completed: progress.completedCount,
      total: levels.count,
      isFirstVisit: progress.completedCount == 0 && id == 1,
    );
  }

  /// The level the main button opens.
  final LevelConfig level;
  final int completed;
  final int total;
  final bool isFirstVisit;

  double get fraction => completed / total;
}
