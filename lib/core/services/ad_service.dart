import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../audio/audio_manager.dart';
import '../constants/ad_config.dart';
import 'ad_policy.dart';

/// Optional advertising. The game must stay fully playable with [NoAdService].
abstract class AdService {
  /// True when a rewarded ad can be shown right now.
  ValueListenable<bool> get rewardedReady;

  /// Shows an ad the player asked for. Completes with true only if the reward
  /// was earned.
  Future<bool> showRewarded();

  /// Counts a win towards the next full-screen ad.
  void levelFinished();

  /// Called between two levels; shows a full-screen ad when one is due.
  Future<void> maybeShowInterstitial();

  /// A banner sized for [width], or null when there is nothing to show.
  Future<Widget?> createBanner(int width);

  /// True where the law gives players a way to change their ad consent.
  Future<bool> privacyOptionsRequired();
  Future<void> showPrivacyOptions();

  void dispose();
}

/// A banner whose ad must be released by whoever asked for it, even if it was
/// never put on screen.
abstract interface class DisposableBanner {
  void release();
}

class NoAdService implements AdService {
  @override
  final ValueNotifier<bool> rewardedReady = ValueNotifier(false);
  @override
  Future<bool> showRewarded() async => false;
  @override
  void levelFinished() {}
  @override
  Future<void> maybeShowInterstitial() async {}
  @override
  Future<Widget?> createBanner(int width) async => null;
  @override
  Future<bool> privacyOptionsRequired() async => false;
  @override
  Future<void> showPrivacyOptions() async {}
  @override
  void dispose() => rewardedReady.dispose();
}

class AdMobService implements AdService {
  AdMobService(this._audio, this._policy);

  final AudioManager _audio;
  final AdPolicy _policy;
  final _initialized = Completer<bool>();
  RewardedAd? _rewarded;
  InterstitialAd? _interstitial;
  Timer? _rewardedRetry;
  Timer? _interstitialRetry;
  int _rewardedRetries = 0;
  bool _disposed = false;

  @override
  final ValueNotifier<bool> rewardedReady = ValueNotifier(false);

  /// Gathers consent (where the law requires it) and then starts AdMob.
  Future<void> init() async {
    try {
      await _gatherConsent();
      if (!await ConsentInformation.instance.canRequestAds()) {
        _initialized.complete(false);
        return;
      }
      await MobileAds.instance.initialize();
      _initialized.complete(true);
      _loadRewarded();
      _loadInterstitial();
    } catch (e) {
      if (kDebugMode) debugPrint('Ads unavailable: $e');
      if (!_initialized.isCompleted) _initialized.complete(false);
    }
  }

  Future<void> _gatherConsent() {
    final done = Completer<void>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () {
        unawaited(
          ConsentForm.loadAndShowConsentFormIfRequired((_) {
            if (!done.isCompleted) done.complete();
          }).catchError((Object _) {
            if (!done.isCompleted) done.complete();
          }),
        );
      },
      (_) {
        if (!done.isCompleted) done.complete();
      },
    );
    return done.future;
  }

  void _loadRewarded() {
    if (_disposed) return;
    unawaited(
      RewardedAd.load(
        adUnitId: AdConfig.rewarded,
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (ad) {
            if (_disposed) {
              ad.dispose();
              return;
            }
            _rewarded = ad;
            _rewardedRetries = 0;
            rewardedReady.value = true;
          },
          onAdFailedToLoad: (_) {
            // Offline or no fill: back off, up to about five minutes.
            final wait = Duration(seconds: 10 << _rewardedRetries.clamp(0, 5));
            _rewardedRetries++;
            _rewardedRetry?.cancel();
            _rewardedRetry = Timer(wait, _loadRewarded);
          },
        ),
      ),
    );
  }

  void _loadInterstitial() {
    if (_disposed) return;
    unawaited(
      InterstitialAd.load(
        adUnitId: AdConfig.interstitial,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) {
            if (_disposed) {
              ad.dispose();
            } else {
              _interstitial = ad;
            }
          },
          onAdFailedToLoad: (_) {
            _interstitialRetry?.cancel();
            _interstitialRetry = Timer(
              const Duration(minutes: 2),
              _loadInterstitial,
            );
          },
        ),
      ),
    );
  }

  @override
  Future<bool> showRewarded() async {
    final ad = _rewarded;
    if (ad == null) return false;
    _rewarded = null;
    rewardedReady.value = false;
    var earned = false;
    final closed = Completer<bool>();
    void finish(Ad ad) {
      ad.dispose();
      _audio.setSuspended(false);
      _loadRewarded();
      if (!closed.isCompleted) closed.complete(earned);
    }

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: finish,
      onAdFailedToShowFullScreenContent: (ad, _) => finish(ad),
    );
    _audio.setSuspended(true);
    try {
      await ad.show(onUserEarnedReward: (_, _) => earned = true);
    } catch (_) {
      if (!closed.isCompleted) finish(ad);
    }
    return closed.future;
  }

  @override
  void levelFinished() => _policy.levelFinished();

  @override
  Future<void> maybeShowInterstitial() async {
    final ad = _interstitial;
    if (ad == null || !_policy.isDue) return;
    _interstitial = null;
    final closed = Completer<void>();
    void finish(Ad ad) {
      ad.dispose();
      _audio.setSuspended(false);
      _loadInterstitial();
      if (!closed.isCompleted) closed.complete();
    }

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (_) => _policy.shown(),
      onAdDismissedFullScreenContent: finish,
      onAdFailedToShowFullScreenContent: (ad, _) => finish(ad),
    );
    _audio.setSuspended(true);
    try {
      await ad.show();
    } catch (_) {
      if (!closed.isCompleted) finish(ad);
    }
    return closed.future;
  }

  @override
  Future<Widget?> createBanner(int width) async {
    if (!await _initialized.future || _disposed) return null;
    final size = await AdSize.getLargeAnchoredAdaptiveBannerAdSize(width);
    if (size == null) return null;
    final loaded = Completer<Widget?>();
    final ad = BannerAd(
      adUnitId: AdConfig.banner,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        // Called again each time the banner refreshes itself.
        onAdLoaded: (ad) {
          if (!loaded.isCompleted) {
            loaded.complete(_BannerView(ad as BannerAd));
          }
        },
        onAdFailedToLoad: (ad, _) {
          // A failed refresh keeps the banner that is already showing.
          if (loaded.isCompleted) return;
          ad.dispose();
          loaded.complete(null);
        },
      ),
    );
    await ad.load();
    return loaded.future;
  }

  @override
  Future<bool> privacyOptionsRequired() async {
    try {
      return await ConsentInformation.instance
              .getPrivacyOptionsRequirementStatus() ==
          PrivacyOptionsRequirementStatus.required;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> showPrivacyOptions() =>
      ConsentForm.showPrivacyOptionsForm((_) {});

  @override
  void dispose() {
    _disposed = true;
    _rewardedRetry?.cancel();
    _interstitialRetry?.cancel();
    _rewarded?.dispose();
    _interstitial?.dispose();
    rewardedReady.dispose();
  }
}

class _BannerView extends StatelessWidget implements DisposableBanner {
  const _BannerView(this.ad);
  final BannerAd ad;

  @override
  void release() => ad.dispose();

  @override
  Widget build(BuildContext context) => SizedBox(
    width: ad.size.width.toDouble(),
    height: ad.size.height.toDouble(),
    child: AdWidget(ad: ad),
  );
}

/// No ads by default; the composition root installs [AdMobService] on phones.
final adServiceProvider = Provider<AdService>((ref) {
  final service = NoAdService();
  ref.onDispose(service.dispose);
  return service;
});
