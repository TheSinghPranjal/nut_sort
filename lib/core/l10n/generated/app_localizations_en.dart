// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get subtitle => 'COLOR PUZZLE';

  @override
  String get play => 'Play';

  @override
  String get continueGame => 'Continue';

  @override
  String get levels => 'Levels';

  @override
  String get island => 'Island';

  @override
  String levelNumber(int level) {
    return 'Level $level';
  }

  @override
  String completedOf(int done, int total) {
    return '$done of $total completed';
  }

  @override
  String get settings => 'Settings';

  @override
  String get music => 'Music';

  @override
  String get sound => 'Sound effects';

  @override
  String get vibration => 'Vibration';

  @override
  String get language => 'Language';

  @override
  String get systemLanguage => 'Device language';

  @override
  String get appearance => 'Appearance';

  @override
  String get lightMode => 'Light Mode';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get systemTheme => 'System Default';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get privacyBody =>
      'Nut Sort stores your progress, rewards and settings only on this device. There is no account, and we do not collect your name, contacts or location.\n\nAds are provided by Google AdMob. To show and measure ads, Google may process your device’s advertising ID, IP address and information about how you interact with ads. Where the law requires it, you are asked for consent first, and you can change that choice later in Settings.\n\nYou can erase all game data at any time with Reset progress or by uninstalling the game.';

  @override
  String get adPrivacy => 'Ad privacy choices';

  @override
  String get resetProgress => 'Reset progress';

  @override
  String get resetBody =>
      'This permanently deletes your levels, coins and island. It cannot be undone.';

  @override
  String get reset => 'Delete';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get back => 'Back';

  @override
  String get undo => 'Undo';

  @override
  String get addBolt => 'Bolt';

  @override
  String get hint => 'Hint';

  @override
  String get restart => 'Restart';

  @override
  String get restartBody => 'Start this level again from the beginning?';

  @override
  String get moves => 'Moves';

  @override
  String get movesLeft => 'Moves left';

  @override
  String get victoryTitle => 'Well done!';

  @override
  String get alreadyRewarded => 'Reward already collected';

  @override
  String get nextLevel => 'Next level';

  @override
  String get replay => 'Replay';

  @override
  String get home => 'Home';

  @override
  String get allLevelsDone => 'You finished every level!';

  @override
  String get stuckTitle => 'No moves left';

  @override
  String get stuckBody => 'Undo a few moves, add a bolt, or start again.';

  @override
  String get limitTitle => 'Out of moves';

  @override
  String get limitBody => 'Undo to win back moves, or start again.';

  @override
  String get hintDeadEnd =>
      'This board can no longer be solved. Undo a few moves.';

  @override
  String get hintUnknown => 'No hint found here. Try undoing a few moves.';

  @override
  String get hintPlay => 'Play this move';

  @override
  String get nothingToUndo => 'Nothing to undo';

  @override
  String get boltLimit => 'Only one extra bolt per level';

  @override
  String unlocksAt(int level) {
    return 'Unlocks at level $level';
  }

  @override
  String offerUndo(int count) {
    return 'Get $count more undos';
  }

  @override
  String get offerBolt => 'Get an extra bolt for this level';

  @override
  String offerHint(int count) {
    return 'Get $count more hints';
  }

  @override
  String get watchAd => 'Watch ad';

  @override
  String get noThanks => 'No thanks';

  @override
  String get notEnoughCoins => 'Not enough coins';

  @override
  String get adNotReady => 'No ad available right now';

  @override
  String get tipSelect => 'Tap a bolt to lift its top nut';

  @override
  String get tipPlace => 'Now tap this bolt to drop it';

  @override
  String get tipMatch => 'A nut fits on an empty bolt or on its own color';

  @override
  String get tipGoal => 'Gather each color on one bolt to win';

  @override
  String get tipEmpty => 'Empty bolts are your workspace';

  @override
  String get tipUndo => 'Wrong move? Undo takes it back';

  @override
  String get tipDrag => 'You can also drag a nut to another bolt';

  @override
  String get tipHint => 'Stuck? A hint shows a good next move';

  @override
  String get tipPlan => 'Check what is underneath before you move';

  @override
  String get tipStars => 'Fewer moves earn more stars';

  @override
  String get tipReady => 'You know the basics. Have fun!';

  @override
  String get tipExtraBolt => 'New: add an extra bolt when space is tight';

  @override
  String get tipLocked => 'Finish as many colors as the lock shows to open it';

  @override
  String get tipLimit => 'Challenge: solve it before the moves run out';

  @override
  String get tipTall => 'Tall bolts hold more. Their color needs the space';

  @override
  String get tipMystery => 'Hidden nuts show their color once they are on top';

  @override
  String get tipFrozen => 'Finish the colors shown on the lock to free a nut';

  @override
  String get tipReveal => 'Each finished color reveals more hidden nuts';

  @override
  String get challenge => 'Challenge';

  @override
  String get beginner => 'Beginner';

  @override
  String get easy => 'Easy';

  @override
  String get medium => 'Medium';

  @override
  String get intermediate => 'Intermediate';

  @override
  String get advanced => 'Advanced';

  @override
  String get hard => 'Hard';

  @override
  String get expert => 'Expert';

  @override
  String get master => 'Master';

  @override
  String get legend => 'Legend';

  @override
  String get mythic => 'Mythic';

  @override
  String get immortal => 'Immortal';

  @override
  String get levelLocked => 'Finish the previous level first';

  @override
  String get build => 'Build';

  @override
  String get built => 'Built';

  @override
  String needLevels(int count) {
    return 'Complete $count levels';
  }

  @override
  String get needScrews => 'Win levels to earn screws';

  @override
  String get islandEmpty => 'Build your first decoration';

  @override
  String get itemPalm => 'Palm tree';

  @override
  String get itemBeach => 'Beach';

  @override
  String get itemGarden => 'Garden';

  @override
  String get itemCottage => 'Cottage';

  @override
  String get itemBridge => 'Bridge';

  @override
  String get itemFountain => 'Fountain';

  @override
  String get itemPine => 'Pine tree';

  @override
  String get itemWindmill => 'Windmill';

  @override
  String get itemStatue => 'Golden nut';

  @override
  String get itemLighthouse => 'Lighthouse';

  @override
  String get itemBalloon => 'Balloon';

  @override
  String get itemCastle => 'Castle';

  @override
  String coinsLabel(int count) {
    return '$count coins';
  }

  @override
  String screwsLabel(int count) {
    return '$count screws';
  }

  @override
  String starsLabel(int count) {
    return '$count of 3 stars';
  }

  @override
  String boltLabel(int number, int count, int capacity) {
    return 'Bolt $number, $count of $capacity nuts';
  }
}
