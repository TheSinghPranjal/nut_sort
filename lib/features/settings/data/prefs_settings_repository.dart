import 'package:shared_preferences/shared_preferences.dart';

import '../domain/game_settings.dart';

class PrefsSettingsRepository implements SettingsRepository {
  const PrefsSettingsRepository(this._prefs);

  final SharedPreferences _prefs;

  static const _music = 'settings.music';
  static const _sound = 'settings.sound';
  static const _haptics = 'settings.haptics';
  static const _language = 'settings.language';
  static const _appearance = 'settings.appearance';

  @override
  GameSettings load() => GameSettings(
    musicEnabled: _prefs.getBool(_music) ?? true,
    soundEnabled: _prefs.getBool(_sound) ?? true,
    hapticsEnabled: _prefs.getBool(_haptics) ?? true,
    languageCode: _prefs.getString(_language),
    appearance: _parseAppearance(_prefs.getString(_appearance)),
  );

  @override
  Future<void> save(GameSettings s) async {
    final code = s.languageCode;
    await Future.wait([
      _prefs.setBool(_music, s.musicEnabled),
      _prefs.setBool(_sound, s.soundEnabled),
      _prefs.setBool(_haptics, s.hapticsEnabled),
      code == null
          ? _prefs.remove(_language)
          : _prefs.setString(_language, code),
      _prefs.setString(_appearance, s.appearance.name),
    ]);
  }

  static Appearance _parseAppearance(String? raw) => switch (raw) {
    'system' => Appearance.system,
    'light' => Appearance.light,
    _ => Appearance.dark,
  };
}
