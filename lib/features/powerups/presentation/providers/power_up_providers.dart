import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../rewards/presentation/providers/reward_providers.dart';
import '../../domain/power_up.dart';

/// Provided by the composition root (app/bootstrap.dart).
final powerUpRepositoryProvider = Provider<PowerUpRepository>(
  (ref) => throw UnimplementedError('powerUpRepositoryProvider not overridden'),
);

final powerUpProvider = NotifierProvider<PowerUpManager, PowerUpInventory>(
  PowerUpManager.new,
);

/// Owns the hint and extra-bolt stock and their purchase rules.
class PowerUpManager extends Notifier<PowerUpInventory> {
  PowerUpRepository get _repository => ref.read(powerUpRepositoryProvider);

  @override
  PowerUpInventory build() => ref.watch(powerUpRepositoryProvider).load();

  bool consumeHint() {
    if (state.hints <= 0) return false;
    _set(
      PowerUpInventory(hints: state.hints - 1, extraBolts: state.extraBolts),
    );
    return true;
  }

  bool consumeExtraBolt() {
    if (state.extraBolts <= 0) return false;
    _set(
      PowerUpInventory(hints: state.hints, extraBolts: state.extraBolts - 1),
    );
    return true;
  }

  /// Takes the coins for one pack of [powerUp]. The caller then delivers it
  /// through [grant] (or, for undo, to the running attempt).
  bool pay(PowerUp powerUp) =>
      ref.read(walletProvider.notifier).spendCoins(powerUp.cost);

  void grant(PowerUp powerUp) {
    switch (powerUp) {
      case PowerUp.undo:
        break; // Delivered to the running attempt by GameController.
      case PowerUp.hint:
        _set(
          PowerUpInventory(
            hints: state.hints + powerUp.pack,
            extraBolts: state.extraBolts,
          ),
        );
      case PowerUp.addBolt:
        _set(
          PowerUpInventory(
            hints: state.hints,
            extraBolts: state.extraBolts + powerUp.pack,
          ),
        );
    }
  }

  Future<void> reset() async {
    await _repository.clear();
    state = const PowerUpInventory();
  }

  void _set(PowerUpInventory next) {
    state = next;
    unawaited(_repository.save(next));
  }
}
