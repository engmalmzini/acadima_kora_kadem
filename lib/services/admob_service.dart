import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../core/constants/admob_config.dart';
import '../core/constants/app_remote_config.dart';

/// Google AdMob — Android only.
abstract final class AdMobService {
  static bool _initialized = false;
  static bool _isLoadingInterstitial = false;
  static bool _isLoadingRewarded = false;
  static InterstitialAd? _interstitialAd;
  static RewardedAd? _rewardedAd;

  static final ValueNotifier<bool> bannerVisibleListenable =
      ValueNotifier<bool>(false);

  static bool get isSupported => !kIsWeb && Platform.isAndroid;

  static bool get isRewardedReady => _rewardedAd != null;

  static Future<void> initialize() async {
    if (!isSupported ||
        _initialized ||
        !AppRemoteConfig.adsEnabled ||
        AppRemoteConfig.appDisabled) {
      return;
    }

    try {
      await MobileAds.instance.initialize();
      _initialized = true;
      _preloadAll();
      debugPrint('AdMob initialized');
    } catch (e, stack) {
      debugPrint('AdMob initialize failed: $e\n$stack');
    }
  }

  static void _preloadAll() {
    _loadInterstitial();
    _loadRewarded();
  }

  static Future<void> hideBanner() async {
    bannerVisibleListenable.value = false;
  }

  static Future<void> syncAdsState() async {
    if (!AppRemoteConfig.adsEnabled || AppRemoteConfig.appDisabled) {
      await hideBanner();
      _disposeInterstitial();
      _disposeRewarded();
      return;
    }
    if (!_initialized) {
      await initialize();
    } else {
      if (_interstitialAd == null && !_isLoadingInterstitial) {
        _loadInterstitial();
      }
      if (_rewardedAd == null && !_isLoadingRewarded) {
        _loadRewarded();
      }
    }
  }

  static void _loadInterstitial() {
    if (!isSupported ||
        !AppRemoteConfig.adsEnabled ||
        AppRemoteConfig.appDisabled ||
        _isLoadingInterstitial) {
      return;
    }

    _isLoadingInterstitial = true;
    InterstitialAd.load(
      adUnitId: AdMobConfig.interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd?.dispose();
          _interstitialAd = ad;
          _isLoadingInterstitial = false;
        },
        onAdFailedToLoad: (error) {
          debugPrint('AdMob interstitial failed: $error');
          _isLoadingInterstitial = false;
        },
      ),
    );
  }

  static void _loadRewarded() {
    if (!isSupported ||
        !AppRemoteConfig.adsEnabled ||
        AppRemoteConfig.appDisabled ||
        _isLoadingRewarded) {
      return;
    }

    _isLoadingRewarded = true;
    RewardedAd.load(
      adUnitId: AdMobConfig.rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd?.dispose();
          _rewardedAd = ad;
          _isLoadingRewarded = false;
        },
        onAdFailedToLoad: (error) {
          debugPrint('AdMob rewarded failed: $error');
          _isLoadingRewarded = false;
        },
      ),
    );
  }

  static Future<bool> showInterstitialIfReady() async {
    if (!isSupported ||
        !_initialized ||
        !AppRemoteConfig.adsEnabled ||
        AppRemoteConfig.appDisabled) {
      return false;
    }

    final ad = _interstitialAd;
    if (ad == null) {
      _loadInterstitial();
      return false;
    }

    final dismissed = Completer<void>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (dismissedAd) {
        dismissedAd.dispose();
        _interstitialAd = null;
        _loadInterstitial();
        if (!dismissed.isCompleted) dismissed.complete();
      },
      onAdFailedToShowFullScreenContent: (failedAd, error) {
        debugPrint('AdMob interstitial show failed: $error');
        failedAd.dispose();
        _interstitialAd = null;
        _loadInterstitial();
        if (!dismissed.isCompleted) dismissed.complete();
      },
    );

    await ad.show();
    await dismissed.future;
    return true;
  }

  /// يعرض إعلان المكافأة إن كان جاهزاً.
  /// يُرجع true فقط إذا أكمل المستخدم المشاهدة واستحق المكافأة.
  static Future<bool> showRewardedIfReady() async {
    if (!isSupported ||
        !_initialized ||
        !AppRemoteConfig.adsEnabled ||
        AppRemoteConfig.appDisabled) {
      return false;
    }

    final ad = _rewardedAd;
    if (ad == null) {
      _loadRewarded();
      return false;
    }

    var earnedReward = false;
    final dismissed = Completer<void>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (dismissedAd) {
        dismissedAd.dispose();
        _rewardedAd = null;
        _loadRewarded();
        if (!dismissed.isCompleted) dismissed.complete();
      },
      onAdFailedToShowFullScreenContent: (failedAd, error) {
        debugPrint('AdMob rewarded show failed: $error');
        failedAd.dispose();
        _rewardedAd = null;
        _loadRewarded();
        if (!dismissed.isCompleted) dismissed.complete();
      },
    );

    await ad.show(
      onUserEarnedReward: (ad, reward) {
        earnedReward = true;
      },
    );
    await dismissed.future;
    return earnedReward;
  }

  static void _disposeInterstitial() {
    _interstitialAd?.dispose();
    _interstitialAd = null;
    _isLoadingInterstitial = false;
  }

  static void _disposeRewarded() {
    _rewardedAd?.dispose();
    _rewardedAd = null;
    _isLoadingRewarded = false;
  }
}
