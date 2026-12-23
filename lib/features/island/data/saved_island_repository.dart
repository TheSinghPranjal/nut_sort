import '../../../core/services/save_game_manager.dart';
import '../domain/island.dart';

class SavedIslandRepository implements IslandRepository {
  const SavedIslandRepository(this._saves);

  final SaveGameManager _saves;

  @override
  IslandProgress load() =>
      _saves.load(SaveDocument.island, IslandProgress.fromJson) ??
      const IslandProgress();

  @override
  Future<void> save(IslandProgress progress) =>
      _saves.save(SaveDocument.island, progress.toJson());

  @override
  Future<void> clear() => _saves.clear(SaveDocument.island);
}
