import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/level_manager.dart';
import '../../domain/level_progress.dart';

/// Provided by the composition root (app/bootstrap.dart).
final levelManagerProvider = Provider<LevelManager>(
  (ref) => throw UnimplementedError('levelManagerProvider not overridden'),
);

/// Provided by the composition root (app/bootstrap.dart).
final progressRepositoryProvider = Provider<ProgressRepository>(
  (ref) =>
      throw UnimplementedError('progressRepositoryProvider not overridden'),
);

final progressProvider = NotifierProvider<ProgressManager, LevelProgress>(
  ProgressManager.new,
);

/// Owns campaign progress: unlocked levels, stars and best results.
class ProgressManager extends Notifier<LevelProgress> {
  ProgressRepository get _repository => ref.read(progressRepositoryProvider);

  @override
  LevelProgress build() => ref
      .watch(progressRepositoryProvider)
      .load()
      .extendedTo(ref.watch(levelManagerProvider).count);

  void markPlayed(int level) => _set(state.played(level));

  void completeLevel(int level, {required int stars, required int moves}) =>
      _set(
        state.completed(
          level,
          earnedStars: stars,
          moves: moves,
          totalLevels: ref.read(levelManagerProvider).count,
        ),
      );

  Future<void> reset() async {
    await _repository.clear();
    state = const LevelProgress();
  }

  void _set(LevelProgress next) {
    state = next;
    unawaited(_repository.save(next));
  }
}
