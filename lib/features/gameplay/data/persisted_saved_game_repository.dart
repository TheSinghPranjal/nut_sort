import '../../../core/services/save_game_manager.dart';
import '../domain/entities/saved_game.dart';
import '../domain/repositories/saved_game_repository.dart';

/// Keeps the most recent unfinished attempts, newest last, so trying another
/// level never throws away a game in progress.
class PersistedSavedGameRepository implements SavedGameRepository {
  PersistedSavedGameRepository(this._saves);

  static const maxGames = 8;

  final SaveGameManager _saves;
  late List<SavedGame> _games =
      _saves.load(
        SaveDocument.session,
        (j) => [
          for (final g in j['games'] as List)
            SavedGame.fromJson(g as Map<String, dynamic>),
        ],
      ) ??
      const [];

  @override
  SavedGame? load(int levelId) {
    for (final g in _games) {
      if (g.snapshot.levelId == levelId) return g;
    }
    return null;
  }

  @override
  Future<void> save(SavedGame game) {
    final others = _without(game.snapshot.levelId);
    final overflow = others.length + 1 - maxGames;
    return _write([...overflow > 0 ? others.skip(overflow) : others, game]);
  }

  @override
  Future<void> clear(int levelId) async {
    if (load(levelId) != null) await _write(_without(levelId));
  }

  @override
  Future<void> clearAll() {
    _games = const [];
    return _saves.clear(SaveDocument.session);
  }

  List<SavedGame> _without(int levelId) => [
    for (final g in _games)
      if (g.snapshot.levelId != levelId) g,
  ];

  Future<void> _write(List<SavedGame> games) {
    _games = games;
    return _saves.save(SaveDocument.session, {
      'games': [for (final g in games) g.toJson()],
    });
  }
}
