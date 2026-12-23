import '../../../core/constants/game_constants.dart';
import 'level_config.dart';

/// Read-only access to the campaign plus rules derived from level data.
class LevelManager {
  LevelManager(List<LevelConfig> levels)
    : levels = List.unmodifiable(levels),
      _byId = {for (final l in levels) l.id: l};

  final List<LevelConfig> levels;
  final Map<int, LevelConfig> _byId;

  int get count => levels.length;

  bool exists(int id) => _byId.containsKey(id);

  LevelConfig level(int id) =>
      _byId[id] ?? (throw ArgumentError.value(id, 'id', 'unknown level'));

  /// The following level, or null after the last one.
  LevelConfig? nextLevel(int id) => _byId[id + 1];

  /// One to three stars. Any finished level earns at least one.
  int starsFor(LevelConfig level, int moves) {
    final three =
        (level.parMoves * GameConstants.threeStarFactor).ceil() +
        GameConstants.threeStarSlack;
    if (moves <= three) return 3;
    if (moves <= (level.parMoves * GameConstants.twoStarFactor).ceil()) {
      return 2;
    }
    return 1;
  }
}
