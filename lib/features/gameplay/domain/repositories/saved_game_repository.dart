import '../entities/saved_game.dart';

/// Unfinished attempts, one per level.
abstract interface class SavedGameRepository {
  SavedGame? load(int levelId);
  Future<void> save(SavedGame game);
  Future<void> clear(int levelId);
  Future<void> clearAll();
}
