import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../../core/constants/admob_config.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_remote_config.dart';
import '../../../services/admob_service.dart';

/// إعلان AdMob مدمج (Native) — للتمارين وصفحات المحتوى.
class AdMobNativeAd extends StatefulWidget {
  final TemplateType templateType;
  final EdgeInsetsGeometry? margin;

  const AdMobNativeAd({
    super.key,
    this.templateType = TemplateType.small,
    this.margin,
  });

  @override
  State<AdMobNativeAd> createState() => _AdMobNativeAdState();
}

class _AdMobNativeAdState extends State<AdMobNativeAd> {
  NativeAd? _nativeAd;
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future<void>.delayed(const Duration(milliseconds: 1200), () {
        if (mounted) _loadNativeAd();
      });
    });
  }

  void _loadNativeAd() {
    if (!AdMobService.isSupported ||
        !AppRemoteConfig.adsEnabled ||
        AppRemoteConfig.appDisabled) return;

    _nativeAd?.dispose();
    _nativeAd = NativeAd(
      adUnitId: AdMobConfig.nativeAdUnitId,
      request: const AdRequest(),
      listener: NativeAdListener(
        onAdLoaded: (ad) {
          if (!mounted) return;
          setState(() => _isLoaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          debugPrint('AdMob native failed: $error');
          if (!mounted) return;
          setState(() {
            _nativeAd = null;
            _isLoaded = false;
          });
        },
      ),
      nativeTemplateStyle: NativeTemplateStyle(
        templateType: widget.templateType,
        mainBackgroundColor: AppColors.cardBackground,
        cornerRadius: 14,
        callToActionTextStyle: NativeTemplateTextStyle(
          textColor: AppColors.textWhite,
          backgroundColor: AppColors.primary,
          style: NativeTemplateFontStyle.bold,
          size: 14,
        ),
        primaryTextStyle: NativeTemplateTextStyle(
          textColor: AppColors.textWhite,
          style: NativeTemplateFontStyle.bold,
          size: 14,
        ),
        secondaryTextStyle: NativeTemplateTextStyle(
          textColor: AppColors.textSecondary,
          style: NativeTemplateFontStyle.normal,
          size: 12,
        ),
        tertiaryTextStyle: NativeTemplateTextStyle(
          textColor: AppColors.textMuted,
          style: NativeTemplateFontStyle.normal,
          size: 11,
        ),
      ),
    )..load();
  }

  @override
  void dispose() {
    _nativeAd?.dispose();
    super.dispose();
  }

  static const double _smallHeight = 100;
  static const double _mediumMinHeight = 380;
  static const double _mediumMaxHeight = 460;
  static const double _mediumAspectRatio = 1.15;

  double _resolveHeight(BuildContext context) {
    if (widget.templateType == TemplateType.small) {
      return _smallHeight;
    }

    final width = MediaQuery.sizeOf(context).width;
    final margin = widget.margin?.resolve(Directionality.of(context)) ??
        EdgeInsets.zero;
    final contentWidth = (width - margin.horizontal).clamp(280.0, width);
    return (contentWidth * _mediumAspectRatio)
        .clamp(_mediumMinHeight, _mediumMaxHeight);
  }

  @override
  Widget build(BuildContext context) {
    if (!AdMobService.isSupported ||
        !AppRemoteConfig.adsEnabled ||
        AppRemoteConfig.appDisabled ||
        !_isLoaded ||
        _nativeAd == null) {
      return const SizedBox.shrink();
    }

    final height = _resolveHeight(context);

    return Padding(
      padding: widget.margin ?? EdgeInsets.zero,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(14),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.hardEdge,
          child: SizedBox(
            width: double.infinity,
            height: height,
            child: AdWidget(ad: _nativeAd!),
          ),
        ),
      ),
    );
  }
}
