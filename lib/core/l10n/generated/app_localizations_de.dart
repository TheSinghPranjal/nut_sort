// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get subtitle => 'FARBPUZZLE';

  @override
  String get play => 'Spielen';

  @override
  String get continueGame => 'Weiter';

  @override
  String get levels => 'Level';

  @override
  String get island => 'Insel';

  @override
  String levelNumber(int level) {
    return 'Level $level';
  }

  @override
  String completedOf(int done, int total) {
    return '$done von $total geschafft';
  }

  @override
  String get settings => 'Einstellungen';

  @override
  String get music => 'Musik';

  @override
  String get sound => 'Soundeffekte';

  @override
  String get vibration => 'Vibration';

  @override
  String get language => 'Sprache';

  @override
  String get systemLanguage => 'Gerätesprache';

  @override
  String get appearance => 'Darstellung';

  @override
  String get lightMode => 'Heller Modus';

  @override
  String get darkMode => 'Dunkler Modus';

  @override
  String get systemTheme => 'Systemstandard';

  @override
  String get privacyPolicy => 'Datenschutz';

  @override
  String get privacyBody =>
      'Nut Sort speichert Fortschritt, Belohnungen und Einstellungen nur auf diesem Gerät. Es gibt kein Konto, und wir erfassen weder Namen noch Kontakte oder Standort.\n\nWerbung kommt von Google AdMob. Um Anzeigen zu zeigen und zu messen, kann Google die Werbe-ID, die IP-Adresse und Informationen über deine Interaktion mit Anzeigen verarbeiten. Wo das Gesetz es verlangt, wirst du vorher um Zustimmung gebeten und kannst sie später in den Einstellungen ändern.\n\nAlle Spieldaten lassen sich mit „Fortschritt löschen“ oder durch Deinstallieren entfernen.';

  @override
  String get adPrivacy => 'Werbeeinstellungen';

  @override
  String get resetProgress => 'Fortschritt löschen';

  @override
  String get resetBody =>
      'Deine Level, Münzen und Insel werden endgültig gelöscht.';

  @override
  String get reset => 'Löschen';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get close => 'Schließen';

  @override
  String get back => 'Zurück';

  @override
  String get undo => 'Zurück';

  @override
  String get addBolt => 'Bolzen';

  @override
  String get hint => 'Tipp';

  @override
  String get restart => 'Neustart';

  @override
  String get restartBody => 'Dieses Level von vorn beginnen?';

  @override
  String get moves => 'Züge';

  @override
  String get movesLeft => 'Übrig';

  @override
  String get victoryTitle => 'Super gemacht!';

  @override
  String get alreadyRewarded => 'Belohnung schon erhalten';

  @override
  String get nextLevel => 'Nächstes Level';

  @override
  String get replay => 'Nochmal';

  @override
  String get home => 'Start';

  @override
  String get allLevelsDone => 'Du hast alle Level geschafft!';

  @override
  String get stuckTitle => 'Keine Züge mehr';

  @override
  String get stuckBody =>
      'Nimm Züge zurück, füge einen Bolzen hinzu oder starte neu.';

  @override
  String get limitTitle => 'Zuglimit erreicht';

  @override
  String get limitBody => 'Nimm Züge zurück oder starte neu.';

  @override
  String get hintDeadEnd =>
      'Dieses Brett ist nicht mehr lösbar. Nimm einige Züge zurück.';

  @override
  String get hintUnknown => 'Kein Tipp gefunden. Nimm einige Züge zurück.';

  @override
  String get hintPlay => 'Zug ausführen';

  @override
  String get nothingToUndo => 'Nichts rückgängig zu machen';

  @override
  String get boltLimit => 'Nur ein Extra-Bolzen pro Level';

  @override
  String unlocksAt(int level) {
    return 'Ab Level $level verfügbar';
  }

  @override
  String offerUndo(int count) {
    return '$count weitere Rücknahmen';
  }

  @override
  String get offerBolt => 'Extra-Bolzen für dieses Level';

  @override
  String offerHint(int count) {
    return '$count weitere Tipps';
  }

  @override
  String get watchAd => 'Werbung ansehen';

  @override
  String get noThanks => 'Nein danke';

  @override
  String get notEnoughCoins => 'Nicht genug Münzen';

  @override
  String get adNotReady => 'Gerade keine Werbung verfügbar';

  @override
  String get tipSelect => 'Tippe auf einen Bolzen, um die Mutter zu heben';

  @override
  String get tipPlace => 'Tippe jetzt auf diesen Bolzen';

  @override
  String get tipMatch => 'Muttern passen auf leere Bolzen oder auf ihre Farbe';

  @override
  String get tipGoal => 'Sammle jede Farbe auf einem Bolzen';

  @override
  String get tipEmpty => 'Leere Bolzen sind dein Arbeitsplatz';

  @override
  String get tipUndo => 'Verzogen? Nimm den Zug zurück';

  @override
  String get tipDrag => 'Du kannst Muttern auch ziehen';

  @override
  String get tipHint => 'Festgefahren? Ein Tipp zeigt den nächsten Zug';

  @override
  String get tipPlan => 'Schau vor dem Zug, was darunter liegt';

  @override
  String get tipStars => 'Weniger Züge bringen mehr Sterne';

  @override
  String get tipReady => 'Du kennst die Grundlagen. Viel Spaß!';

  @override
  String get tipExtraBolt => 'Neu: Extra-Bolzen, wenn der Platz knapp wird';

  @override
  String get tipLocked => 'Schließe so viele Farben ab, wie das Schloss zeigt';

  @override
  String get tipLimit => 'Herausforderung: Löse es, bevor die Züge ausgehen';

  @override
  String get tipTall => 'Hohe Bolzen fassen mehr Muttern einer Farbe';

  @override
  String get tipMystery => 'Verdeckte Muttern zeigen oben ihre Farbe';

  @override
  String get tipFrozen =>
      'Schließe die gezeigten Farben ab, um die Mutter zu befreien';

  @override
  String get tipReveal => 'Jede fertige Farbe deckt weitere Muttern auf';

  @override
  String get challenge => 'Herausforderung';

  @override
  String get beginner => 'Anfänger';

  @override
  String get easy => 'Leicht';

  @override
  String get medium => 'Mittel';

  @override
  String get intermediate => 'Fortgeschritten';

  @override
  String get advanced => 'Anspruchsvoll';

  @override
  String get hard => 'Schwer';

  @override
  String get expert => 'Experte';

  @override
  String get master => 'Meister';

  @override
  String get legend => 'Legende';

  @override
  String get mythic => 'Mythisch';

  @override
  String get immortal => 'Unsterblich';

  @override
  String get levelLocked => 'Schließe zuerst das vorige Level ab';

  @override
  String get build => 'Bauen';

  @override
  String get built => 'Gebaut';

  @override
  String needLevels(int count) {
    return 'Schließe $count Level ab';
  }

  @override
  String get needScrews => 'Gewinne Level für mehr Schrauben';

  @override
  String get islandEmpty => 'Baue deine erste Dekoration';

  @override
  String get itemPalm => 'Palme';

  @override
  String get itemBeach => 'Strand';

  @override
  String get itemGarden => 'Garten';

  @override
  String get itemCottage => 'Häuschen';

  @override
  String get itemBridge => 'Brücke';

  @override
  String get itemFountain => 'Brunnen';

  @override
  String get itemPine => 'Tanne';

  @override
  String get itemWindmill => 'Windmühle';

  @override
  String get itemStatue => 'Goldene Mutter';

  @override
  String get itemLighthouse => 'Leuchtturm';

  @override
  String get itemBalloon => 'Ballon';

  @override
  String get itemCastle => 'Schloss';

  @override
  String coinsLabel(int count) {
    return '$count Münzen';
  }

  @override
  String screwsLabel(int count) {
    return '$count Schrauben';
  }

  @override
  String starsLabel(int count) {
    return '$count von 3 Sternen';
  }

  @override
  String boltLabel(int number, int count, int capacity) {
    return 'Bolzen $number, $count von $capacity Muttern';
  }
}
