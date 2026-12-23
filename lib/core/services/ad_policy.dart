import '../constants/game_constants.dart';

/// Decides when a full-screen ad may appear between two levels. Never during a
/// puzzle: only AdService.maybeShowInterstitial, called after a win, uses it.
class AdPolicy {
  int _finishedSinceAd = 0;
  DateTime? _lastShown;

  void levelFinished() => _finishedSinceAd++;

  bool shouldShow({required int finishedLevel, required DateTime now}) =>
      finishedLevel >= GameConstants.interstitialFirstLevel &&
      _finishedSinceAd >= GameConstants.interstitialEveryLevels &&
      (_lastShown == null ||
          now.difference(_lastShown!) >= GameConstants.interstitialMinGap);

  void shown(DateTime now) {
    _finishedSinceAd = 0;
    _lastShown = now;
  }
}
