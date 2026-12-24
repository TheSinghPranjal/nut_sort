import '../constants/game_constants.dart';

/// Decides when a full-screen ad may appear between two levels: once every
/// [GameConstants.interstitialEveryLevels] wins. When no ad could be shown it
/// stays due, so it appears after the next win instead.
class AdPolicy {
  AdPolicy({int finishedSinceAd = 0, this.onChanged})
    : _finishedSinceAd = finishedSinceAd;

  /// Receives the new count, so it can be kept across app restarts.
  final void Function(int finishedSinceAd)? onChanged;
  int _finishedSinceAd;

  bool get isDue => _finishedSinceAd >= GameConstants.interstitialEveryLevels;

  void levelFinished() => _set(_finishedSinceAd + 1);

  void shown() => _set(0);

  void _set(int count) {
    _finishedSinceAd = count;
    onChanged?.call(count);
  }
}
