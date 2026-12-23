/// Tunable numbers for gameplay, economy and ads. Nothing here needs Flutter.
abstract final class GameConstants {
  static const totalLevels = 2000;
  static const levelsAsset = 'assets/levels/levels.json';

  // Stars: moves allowed relative to the verified solution length.
  static const threeStarFactor = 1.15;
  static const threeStarSlack = 1;
  static const twoStarFactor = 1.6;

  // Power-ups.
  static const freeUndosPerAttempt = 5;
  static const undoPackSize = 3;
  static const maxExtraBolts = 1;
  static const extraBoltUnlockLevel = 21;
  static const startingHints = 3;
  static const startingExtraBolts = 2;
  static const undoPackCost = 15;
  static const hintCost = 25;
  static const extraBoltCost = 60;
  static const startingCoins = 100;

  static const hintSolverNodes = 60000;

  // Ads.
  static const interstitialFirstLevel = 10;
  static const interstitialEveryLevels = 4;
  static const interstitialMinGap = Duration(minutes: 3);
}
