import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/audio/audio_manager.dart';
import '../core/services/ad_policy.dart';
import '../core/services/ad_service.dart';
import '../core/services/key_value_store.dart';
import '../core/services/save_game_manager.dart';
import '../features/gameplay/data/persisted_saved_game_repository.dart';
import '../features/gameplay/presentation/providers/game_controller.dart';
import '../features/island/data/saved_island_repository.dart';
import '../features/island/presentation/providers/island_providers.dart';
import '../features/levels/data/asset_level_repository.dart';
import '../features/levels/data/saved_progress_repository.dart';
import '../features/levels/domain/level_manager.dart';
import '../features/levels/presentation/providers/level_providers.dart';
import '../features/powerups/data/saved_power_up_repository.dart';
import '../features/powerups/presentation/providers/power_up_providers.dart';
import '../features/rewards/data/saved_wallet_repository.dart';
import '../features/rewards/presentation/providers/reward_providers.dart';
import '../features/settings/data/prefs_settings_repository.dart';
import '../features/settings/presentation/providers/settings_providers.dart';

/// Composition root: the only place where interfaces meet implementations.
/// Tests call it with an in-memory [store] and get the real object graph.
Future<List<Override>> createOverrides({
  required KeyValueStore store,
  required SharedPreferences preferences,
}) async {
  final saves = SaveGameManager(store);
  final levels = await const AssetLevelRepository().loadLevels();
  return [
    levelManagerProvider.overrideWithValue(LevelManager(levels)),
    progressRepositoryProvider.overrideWithValue(
      SavedProgressRepository(saves),
    ),
    walletRepositoryProvider.overrideWithValue(SavedWalletRepository(saves)),
    powerUpRepositoryProvider.overrideWithValue(SavedPowerUpRepository(saves)),
    islandRepositoryProvider.overrideWithValue(SavedIslandRepository(saves)),
    savedGameRepositoryProvider.overrideWithValue(
      PersistedSavedGameRepository(saves),
    ),
    settingsRepositoryProvider.overrideWithValue(
      PrefsSettingsRepository(preferences),
    ),
  ];
}

const _finishedSinceAdKey = 'ads.finishedSinceInterstitial';

/// Device services that need plugins. They start in the background, so a slow
/// or missing service never delays the first frame.
List<Override> createPlatformOverrides(SharedPreferences preferences) => [
  audioManagerProvider.overrideWith((ref) {
    final audio = PlayersAudioManager();
    unawaited(audio.init());
    ref.onDispose(audio.dispose);
    return audio;
  }),
  if (!kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS))
    adServiceProvider.overrideWith((ref) {
      final ads = AdMobService(
        ref.read(audioManagerProvider),
        AdPolicy(
          finishedSinceAd: preferences.getInt(_finishedSinceAdKey) ?? 0,
          onChanged: (count) =>
              unawaited(preferences.setInt(_finishedSinceAdKey, count)),
        ),
      );
      unawaited(ads.init());
      ref.onDispose(ads.dispose);
      return ads;
    }),
];

Future<KeyValueStore> openStore() async {
  try {
    return await HiveKeyValueStore.open();
  } catch (e) {
    if (kDebugMode) {
      debugPrint('Storage unavailable, progress will not be kept: $e');
    }
    return MemoryKeyValueStore();
  }
}
