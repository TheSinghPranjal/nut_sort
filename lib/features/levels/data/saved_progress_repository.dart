import '../../../core/services/save_game_manager.dart';
import '../domain/level_progress.dart';

class SavedProgressRepository implements ProgressRepository {
  const SavedProgressRepository(this._saves);

  final SaveGameManager _saves;

  @override
  LevelProgress load() =>
      _saves.load(SaveDocument.progress, LevelProgress.fromJson) ??
      const LevelProgress();

  @override
  Future<void> save(LevelProgress progress) =>
      _saves.save(SaveDocument.progress, progress.toJson());

  @override
  Future<void> clear() => _saves.clear(SaveDocument.progress);
}
