import '../../../core/services/save_game_manager.dart';
import '../domain/wallet.dart';

class SavedWalletRepository implements WalletRepository {
  const SavedWalletRepository(this._saves);

  final SaveGameManager _saves;

  @override
  Wallet load() =>
      _saves.load(SaveDocument.wallet, Wallet.fromJson) ?? const Wallet();

  @override
  Future<void> save(Wallet wallet) =>
      _saves.save(SaveDocument.wallet, wallet.toJson());

  @override
  Future<void> clear() => _saves.clear(SaveDocument.wallet);
}
