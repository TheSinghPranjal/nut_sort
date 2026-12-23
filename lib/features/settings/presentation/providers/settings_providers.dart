import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/game_settings.dart';

/// Provided by the composition root (app/bootstrap.dart).
final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) =>
      throw UnimplementedError('settingsRepositoryProvider not overridden'),
);

final settingsProvider = NotifierProvider<SettingsNotifier, GameSettings>(
  SettingsNotifier.new,
);

class SettingsNotifier extends Notifier<GameSettings> {
  @override
  GameSettings build() => ref.watch(settingsRepositoryProvider).load();

  void setMusic(bool on) => _set(state.copyWith(musicEnabled: on));
  void setSound(bool on) => _set(state.copyWith(soundEnabled: on));
  void setHaptics(bool on) => _set(state.copyWith(hapticsEnabled: on));
  void setLanguage(String? code) =>
      _set(state.copyWith(languageCode: () => code));
  void setAppearance(Appearance appearance) =>
      _set(state.copyWith(appearance: appearance));

  void _set(GameSettings next) {
    state = next;
    unawaited(ref.read(settingsRepositoryProvider).save(next));
  }
}
