import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('hi'),
    Locale('pt'),
  ];

  /// No description provided for @subtitle.
  ///
  /// In en, this message translates to:
  /// **'COLOR PUZZLE'**
  String get subtitle;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @continueGame.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueGame;

  /// No description provided for @levels.
  ///
  /// In en, this message translates to:
  /// **'Levels'**
  String get levels;

  /// No description provided for @island.
  ///
  /// In en, this message translates to:
  /// **'Island'**
  String get island;

  /// No description provided for @levelNumber.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String levelNumber(int level);

  /// No description provided for @completedOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} completed'**
  String completedOf(int done, int total);

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @music.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get music;

  /// No description provided for @sound.
  ///
  /// In en, this message translates to:
  /// **'Sound effects'**
  String get sound;

  /// No description provided for @vibration.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get vibration;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @systemLanguage.
  ///
  /// In en, this message translates to:
  /// **'Device language'**
  String get systemLanguage;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @lightMode.
  ///
  /// In en, this message translates to:
  /// **'Light Mode'**
  String get lightMode;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// No description provided for @systemTheme.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get systemTheme;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @privacyBody.
  ///
  /// In en, this message translates to:
  /// **'Nut Sort stores your progress, rewards and settings only on this device. There is no account, and we do not collect your name, contacts or location.\n\nAds are provided by Google AdMob. To show and measure ads, Google may process your device’s advertising ID, IP address and information about how you interact with ads. Where the law requires it, you are asked for consent first, and you can change that choice later in Settings.\n\nYou can erase all game data at any time with Reset progress or by uninstalling the game.'**
  String get privacyBody;

  /// No description provided for @adPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Ad privacy choices'**
  String get adPrivacy;

  /// No description provided for @resetProgress.
  ///
  /// In en, this message translates to:
  /// **'Reset progress'**
  String get resetProgress;

  /// No description provided for @resetBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your levels, coins and island. It cannot be undone.'**
  String get resetBody;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get reset;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @addBolt.
  ///
  /// In en, this message translates to:
  /// **'Bolt'**
  String get addBolt;

  /// No description provided for @hint.
  ///
  /// In en, this message translates to:
  /// **'Hint'**
  String get hint;

  /// No description provided for @restart.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get restart;

  /// No description provided for @restartBody.
  ///
  /// In en, this message translates to:
  /// **'Start this level again from the beginning?'**
  String get restartBody;

  /// No description provided for @moves.
  ///
  /// In en, this message translates to:
  /// **'Moves'**
  String get moves;

  /// No description provided for @movesLeft.
  ///
  /// In en, this message translates to:
  /// **'Moves left'**
  String get movesLeft;

  /// No description provided for @victoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Well done!'**
  String get victoryTitle;

  /// No description provided for @alreadyRewarded.
  ///
  /// In en, this message translates to:
  /// **'Reward already collected'**
  String get alreadyRewarded;

  /// No description provided for @nextLevel.
  ///
  /// In en, this message translates to:
  /// **'Next level'**
  String get nextLevel;

  /// No description provided for @replay.
  ///
  /// In en, this message translates to:
  /// **'Replay'**
  String get replay;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @allLevelsDone.
  ///
  /// In en, this message translates to:
  /// **'You finished every level!'**
  String get allLevelsDone;

  /// No description provided for @stuckTitle.
  ///
  /// In en, this message translates to:
  /// **'No moves left'**
  String get stuckTitle;

  /// No description provided for @stuckBody.
  ///
  /// In en, this message translates to:
  /// **'Undo a few moves, add a bolt, or start again.'**
  String get stuckBody;

  /// No description provided for @limitTitle.
  ///
  /// In en, this message translates to:
  /// **'Out of moves'**
  String get limitTitle;

  /// No description provided for @limitBody.
  ///
  /// In en, this message translates to:
  /// **'Undo to win back moves, or start again.'**
  String get limitBody;

  /// No description provided for @hintDeadEnd.
  ///
  /// In en, this message translates to:
  /// **'This board can no longer be solved. Undo a few moves.'**
  String get hintDeadEnd;

  /// No description provided for @hintUnknown.
  ///
  /// In en, this message translates to:
  /// **'No hint found here. Try undoing a few moves.'**
  String get hintUnknown;

  /// No description provided for @hintPlay.
  ///
  /// In en, this message translates to:
  /// **'Play this move'**
  String get hintPlay;

  /// No description provided for @nothingToUndo.
  ///
  /// In en, this message translates to:
  /// **'Nothing to undo'**
  String get nothingToUndo;

  /// No description provided for @boltLimit.
  ///
  /// In en, this message translates to:
  /// **'Only one extra bolt per level'**
  String get boltLimit;

  /// No description provided for @unlocksAt.
  ///
  /// In en, this message translates to:
  /// **'Unlocks at level {level}'**
  String unlocksAt(int level);

  /// No description provided for @offerUndo.
  ///
  /// In en, this message translates to:
  /// **'Get {count} more undos'**
  String offerUndo(int count);

  /// No description provided for @offerBolt.
  ///
  /// In en, this message translates to:
  /// **'Get an extra bolt for this level'**
  String get offerBolt;

  /// No description provided for @offerHint.
  ///
  /// In en, this message translates to:
  /// **'Get {count} more hints'**
  String offerHint(int count);

  /// No description provided for @watchAd.
  ///
  /// In en, this message translates to:
  /// **'Watch ad'**
  String get watchAd;

  /// No description provided for @noThanks.
  ///
  /// In en, this message translates to:
  /// **'No thanks'**
  String get noThanks;

  /// No description provided for @notEnoughCoins.
  ///
  /// In en, this message translates to:
  /// **'Not enough coins'**
  String get notEnoughCoins;

  /// No description provided for @adNotReady.
  ///
  /// In en, this message translates to:
  /// **'No ad available right now'**
  String get adNotReady;

  /// No description provided for @tipSelect.
  ///
  /// In en, this message translates to:
  /// **'Tap a bolt to lift its top nut'**
  String get tipSelect;

  /// No description provided for @tipPlace.
  ///
  /// In en, this message translates to:
  /// **'Now tap this bolt to drop it'**
  String get tipPlace;

  /// No description provided for @tipMatch.
  ///
  /// In en, this message translates to:
  /// **'A nut fits on an empty bolt or on its own color'**
  String get tipMatch;

  /// No description provided for @tipGoal.
  ///
  /// In en, this message translates to:
  /// **'Gather each color on one bolt to win'**
  String get tipGoal;

  /// No description provided for @tipEmpty.
  ///
  /// In en, this message translates to:
  /// **'Empty bolts are your workspace'**
  String get tipEmpty;

  /// No description provided for @tipUndo.
  ///
  /// In en, this message translates to:
  /// **'Wrong move? Undo takes it back'**
  String get tipUndo;

  /// No description provided for @tipDrag.
  ///
  /// In en, this message translates to:
  /// **'You can also drag a nut to another bolt'**
  String get tipDrag;

  /// No description provided for @tipHint.
  ///
  /// In en, this message translates to:
  /// **'Stuck? A hint shows a good next move'**
  String get tipHint;

  /// No description provided for @tipPlan.
  ///
  /// In en, this message translates to:
  /// **'Check what is underneath before you move'**
  String get tipPlan;

  /// No description provided for @tipStars.
  ///
  /// In en, this message translates to:
  /// **'Fewer moves earn more stars'**
  String get tipStars;

  /// No description provided for @tipReady.
  ///
  /// In en, this message translates to:
  /// **'You know the basics. Have fun!'**
  String get tipReady;

  /// No description provided for @tipExtraBolt.
  ///
  /// In en, this message translates to:
  /// **'New: add an extra bolt when space is tight'**
  String get tipExtraBolt;

  /// No description provided for @tipLocked.
  ///
  /// In en, this message translates to:
  /// **'Finish as many colors as the lock shows to open it'**
  String get tipLocked;

  /// No description provided for @tipLimit.
  ///
  /// In en, this message translates to:
  /// **'Challenge: solve it before the moves run out'**
  String get tipLimit;

  /// No description provided for @tipTall.
  ///
  /// In en, this message translates to:
  /// **'Tall bolts hold more. Their color needs the space'**
  String get tipTall;

  /// No description provided for @tipMystery.
  ///
  /// In en, this message translates to:
  /// **'Hidden nuts show their color once they are on top'**
  String get tipMystery;

  /// No description provided for @tipFrozen.
  ///
  /// In en, this message translates to:
  /// **'Finish the colors shown on the lock to free a nut'**
  String get tipFrozen;

  /// No description provided for @tipReveal.
  ///
  /// In en, this message translates to:
  /// **'Each finished color reveals more hidden nuts'**
  String get tipReveal;

  /// No description provided for @challenge.
  ///
  /// In en, this message translates to:
  /// **'Challenge'**
  String get challenge;

  /// No description provided for @beginner.
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get beginner;

  /// No description provided for @easy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get easy;

  /// No description provided for @medium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get medium;

  /// No description provided for @intermediate.
  ///
  /// In en, this message translates to:
  /// **'Intermediate'**
  String get intermediate;

  /// No description provided for @advanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get advanced;

  /// No description provided for @hard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get hard;

  /// No description provided for @expert.
  ///
  /// In en, this message translates to:
  /// **'Expert'**
  String get expert;

  /// No description provided for @master.
  ///
  /// In en, this message translates to:
  /// **'Master'**
  String get master;

  /// No description provided for @legend.
  ///
  /// In en, this message translates to:
  /// **'Legend'**
  String get legend;

  /// No description provided for @mythic.
  ///
  /// In en, this message translates to:
  /// **'Mythic'**
  String get mythic;

  /// No description provided for @immortal.
  ///
  /// In en, this message translates to:
  /// **'Immortal'**
  String get immortal;

  /// No description provided for @levelLocked.
  ///
  /// In en, this message translates to:
  /// **'Finish the previous level first'**
  String get levelLocked;

  /// No description provided for @build.
  ///
  /// In en, this message translates to:
  /// **'Build'**
  String get build;

  /// No description provided for @built.
  ///
  /// In en, this message translates to:
  /// **'Built'**
  String get built;

  /// No description provided for @needLevels.
  ///
  /// In en, this message translates to:
  /// **'Complete {count} levels'**
  String needLevels(int count);

  /// No description provided for @needScrews.
  ///
  /// In en, this message translates to:
  /// **'Win levels to earn screws'**
  String get needScrews;

  /// No description provided for @islandEmpty.
  ///
  /// In en, this message translates to:
  /// **'Build your first decoration'**
  String get islandEmpty;

  /// No description provided for @itemPalm.
  ///
  /// In en, this message translates to:
  /// **'Palm tree'**
  String get itemPalm;

  /// No description provided for @itemBeach.
  ///
  /// In en, this message translates to:
  /// **'Beach'**
  String get itemBeach;

  /// No description provided for @itemGarden.
  ///
  /// In en, this message translates to:
  /// **'Garden'**
  String get itemGarden;

  /// No description provided for @itemCottage.
  ///
  /// In en, this message translates to:
  /// **'Cottage'**
  String get itemCottage;

  /// No description provided for @itemBridge.
  ///
  /// In en, this message translates to:
  /// **'Bridge'**
  String get itemBridge;

  /// No description provided for @itemFountain.
  ///
  /// In en, this message translates to:
  /// **'Fountain'**
  String get itemFountain;

  /// No description provided for @itemPine.
  ///
  /// In en, this message translates to:
  /// **'Pine tree'**
  String get itemPine;

  /// No description provided for @itemWindmill.
  ///
  /// In en, this message translates to:
  /// **'Windmill'**
  String get itemWindmill;

  /// No description provided for @itemStatue.
  ///
  /// In en, this message translates to:
  /// **'Golden nut'**
  String get itemStatue;

  /// No description provided for @itemLighthouse.
  ///
  /// In en, this message translates to:
  /// **'Lighthouse'**
  String get itemLighthouse;

  /// No description provided for @itemBalloon.
  ///
  /// In en, this message translates to:
  /// **'Balloon'**
  String get itemBalloon;

  /// No description provided for @itemCastle.
  ///
  /// In en, this message translates to:
  /// **'Castle'**
  String get itemCastle;

  /// No description provided for @coinsLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} coins'**
  String coinsLabel(int count);

  /// No description provided for @screwsLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} screws'**
  String screwsLabel(int count);

  /// No description provided for @starsLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} of 3 stars'**
  String starsLabel(int count);

  /// No description provided for @boltLabel.
  ///
  /// In en, this message translates to:
  /// **'Bolt {number}, {count} of {capacity} nuts'**
  String boltLabel(int number, int count, int capacity);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'hi',
    'pt',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'hi':
      return AppLocalizationsHi();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
