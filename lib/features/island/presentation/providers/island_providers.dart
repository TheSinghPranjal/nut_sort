import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../levels/presentation/providers/level_providers.dart';
import '../../../rewards/presentation/providers/reward_providers.dart';
import '../../domain/island.dart';

enum BuildCheck { ready, alreadyBuilt, needsLevels, needsScrews }

/// Provided by the composition root (app/bootstrap.dart).
final islandRepositoryProvider = Provider<IslandRepository>(
  (ref) => throw UnimplementedError('islandRepositoryProvider not overridden'),
);

final islandProvider = NotifierProvider<IslandManager, IslandProgress>(
  IslandManager.new,
);

/// Optional side progression. The puzzle never depends on it.
class IslandManager extends Notifier<IslandProgress> {
  IslandRepository get _repository => ref.read(islandRepositoryProvider);

  @override
  IslandProgress build() => ref.watch(islandRepositoryProvider).load();

  BuildCheck check(IslandItem item) {
    if (state.built.contains(item.id)) return BuildCheck.alreadyBuilt;
    if (ref.read(progressProvider).completedCount < item.levelsRequired) {
      return BuildCheck.needsLevels;
    }
    if (ref.read(walletProvider).screws < item.cost) {
      return BuildCheck.needsScrews;
    }
    return BuildCheck.ready;
  }

  bool construct(IslandItem item) {
    if (check(item) != BuildCheck.ready) return false;
    if (!ref.read(walletProvider.notifier).spendScrews(item.cost)) return false;
    state = state.withItem(item.id);
    unawaited(_repository.save(state));
    return true;
  }

  Future<void> reset() async {
    await _repository.clear();
    state = const IslandProgress();
  }
}
