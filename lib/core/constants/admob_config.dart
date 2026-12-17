/// مفاتيح AdMob — من https://admob.google.com
///
/// يجب أن يطابق [androidAppId] القيمة في
/// android/app/src/main/res/values/strings.xml
abstract final class AdMobConfig {
  static const String androidAppId =
      'ca-app-pub-4744876074298605~7238373488';

  /// بانر — أعلى شاشات التبويب الرئيسية
  static const String bannerAdUnitId =
      'ca-app-pub-4744876074298605/3606671694';

  /// بيني — بين التمارين وبين أسئلة اختبار التقييم
  static const String interstitialAdUnitId =
      'ca-app-pub-4744876074298605/6613320438';

  /// بمكافأة — تمارين اختيارية + فتح البطاقة الذهبية
  static const String rewardedAdUnitId =
      'ca-app-pub-4744876074298605/7354345017';

  /// مدمج (Native) — صفحة التمارين وصفحات المحتوى
  static const String nativeAdUnitId =
      'ca-app-pub-4744876074298605/3415100005';
}
