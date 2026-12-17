import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../../core/constants/admob_config.dart';
import '../../../core/constants/app_remote_config.dart';
import '../../../services/admob_service.dart';

/// بانر AdMob في أعلى الشاشة.
class AdMobTopBanner extends StatefulWidget {
  const AdMobTopBanner({super.key});

  @override
  State<AdMobTopBanner> createState() => _AdMobTopBannerState();
}

class _AdMobTopBannerState extends State<AdMobTopBanner> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future<void>.delayed(const Duration(milliseconds: 800), () {
        if (mounted) _loadBanner();
      });
    });
  }

  @override
  void didUpdateWidget(covariant AdMobTopBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!AppRemoteConfig.adsEnabled || AppRemoteConfig.appDisabled) {
      _disposeBanner();
    } else if (_bannerAd == null) {
      _loadBanner();
    }
  }

  void _loadBanner() {
    if (!AdMobService.isSupported ||
        !AppRemoteConfig.adsEnabled ||
        AppRemoteConfig.appDisabled) {
      return;
    }

    _bannerAd?.dispose();
    _bannerAd = BannerAd(
      adUnitId: AdMobConfig.bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted) return;
          AdMobService.bannerVisibleListenable.value = true;
          setState(() => _isLoaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          AdMobService.bannerVisibleListenable.value = false;
          if (!mounted) return;
          setState(() {
            _bannerAd = null;
            _isLoaded = false;
          });
          debugPrint('AdMob banner failed: $error');
        },
      ),
    )..load();
  }

  void _disposeBanner() {
    _bannerAd?.dispose();
    _bannerAd = null;
    _isLoaded = false;
    AdMobService.bannerVisibleListenable.value = false;
  }

  @override
  void dispose() {
    _disposeBanner();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!AdMobService.isSupported ||
        !AppRemoteConfig.adsEnabled ||
        AppRemoteConfig.appDisabled ||
        !_isLoaded ||
        _bannerAd == null) {
      return const SizedBox.shrink();
    }

    return Center(
      child: SizedBox(
        width: _bannerAd!.size.width.toDouble(),
        height: _bannerAd!.size.height.toDouble(),
        child: AdWidget(ad: _bannerAd!),
      ),
    );
  }
}
