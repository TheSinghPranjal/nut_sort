import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../levels/domain/level_config.dart';
import '../../domain/reward_policy.dart';
import '../../domain/wallet.dart';

/// Provided by the composition root (app/bootstrap.dart).
final walletRepositoryProvider = Provider<WalletRepository>(
  (ref) => throw UnimplementedError('walletRepositoryProvider not overridden'),
);

final walletProvider = NotifierProvider<RewardManager, Wallet>(
  RewardManager.new,
);

/// Owns coins and screws. Every level pays out at most once, ever.
class RewardManager extends Notifier<Wallet> {
  static const _policy = RewardPolicy();

  WalletRepository get _repository => ref.read(walletRepositoryProvider);

  @override
  Wallet build() => ref.watch(walletRepositoryProvider).load();

  /// Pays the first-clear reward, or nothing if [level] was already rewarded.
  LevelReward claimLevel(LevelConfig level, int stars) {
    if (state.rewardedLevels.contains(level.id)) return LevelReward.none;
    final reward = _policy.firstClear(level, stars);
    _set(
      Wallet(
        coins: state.coins + reward.coins,
        screws: state.screws + reward.screws,
        rewardedLevels: {...state.rewardedLevels, level.id},
      ),
    );
    return reward;
  }

  bool spendCoins(int amount) {
    if (state.coins < amount) return false;
    _set(state.copyWith(coins: state.coins - amount));
    return true;
  }

  bool spendScrews(int amount) {
    if (state.screws < amount) return false;
    _set(state.copyWith(screws: state.screws - amount));
    return true;
  }

  Future<void> reset() async {
    await _repository.clear();
    state = const Wallet();
  }

  void _set(Wallet next) {
    state = next;
    unawaited(_repository.save(next));
  }
}
