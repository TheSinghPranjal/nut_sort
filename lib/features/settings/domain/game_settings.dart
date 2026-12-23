/// Light, dark, or follow the device. Dark is the original look of the game.
enum Appearance { system, light, dark }

class GameSettings {
  const GameSettings({
    this.musicEnabled = true,
    this.soundEnabled = true,
    this.hapticsEnabled = true,
    this.languageCode,
    this.appearance = Appearance.dark,
  });

  final bool musicEnabled;
  final bool soundEnabled;
  final bool hapticsEnabled;

  /// Null follows the device language.
  final String? languageCode;

  final Appearance appearance;

  GameSettings copyWith({
    bool? musicEnabled,
    bool? soundEnabled,
    bool? hapticsEnabled,
    String? Function()? languageCode,
    Appearance? appearance,
  }) => GameSettings(
    musicEnabled: musicEnabled ?? this.musicEnabled,
    soundEnabled: soundEnabled ?? this.soundEnabled,
    hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
    languageCode: languageCode == null ? this.languageCode : languageCode(),
    appearance: appearance ?? this.appearance,
  );
}

abstract interface class SettingsRepository {
  GameSettings load();
  Future<void> save(GameSettings settings);
}
