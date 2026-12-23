import '../../../core/services/save_game_manager.dart';
import '../domain/power_up.dart';

class SavedPowerUpRepository implements PowerUpRepository {
  const SavedPowerUpRepository(this._saves);

  final SaveGameManager _saves;

  @override
  PowerUpInventory load() =>
      _saves.load(SaveDocument.powerUps, PowerUpInventory.fromJson) ??
      const PowerUpInventory();

  @override
  Future<void> save(PowerUpInventory inventory) =>
      _saves.save(SaveDocument.powerUps, inventory.toJson());

  @override
  Future<void> clear() => _saves.clear(SaveDocument.powerUps);
}
