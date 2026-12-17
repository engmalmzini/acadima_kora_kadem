/// إعدادات رفع الوسائط على استضافة Hostinger.
///
/// عدّل القيم أدناه لتطابق موقعك (الرابط الذي رفعت عليه السكربت).
class HostingerConfig {
  /// رابط سكربت الرفع على Hostinger — مثال:
  /// https://yourdomain.com/acadima/api/upload.php
  static const String uploadEndpoint =
      'https://tixorat.shop/acadima/api/upload.php';

  /// صفحة حذف الحساب (Google Play Data safety)
  static const String accountDeletionUrl =
      'https://tixorat.shop/acadima/delete-account.html';

  /// إعدادات التطبيق العامة (تفعيل الإعلانات)
  static const String appConfigEndpoint =
      'https://tixorat.shop/acadima/api/app_config.php';

  /// لوحة تحكم الأدمن (API)
  static const String adminEndpoint =
      'https://tixorat.shop/acadima/api/admin.php';

  /// إشعارات FCM التفاعلية (متابعة / إعجاب / تعليق)
  static const String notifyPushEndpoint =
      'https://tixorat.shop/acadima/api/notify_push.php';

  /// المفتاح السري — يجب أن يطابق ACADIMA_UPLOAD_API_KEY في .env على السيرفر.
  static const String uploadApiKey =
      '852243e73aebb436727bbc23d079cdd54c9f8480ea94a6f7';

  /// البادئة العامة لعرض ملفات المنشورات (وتُخزَّن صور الملفات الشخصية هنا أيضاً).
  static const String publicMediaBaseUrl =
      'https://tixorat.shop/acadima/uploads/posts/';

  /// فيديوهات تمارين المراكز على Hostinger.
  /// المسار النهائي: uploads/training/  — والاحتياطي: uploads/posts/tv_<code>.mp4
  static const String publicTrainingVideosBaseUrl =
      'https://tixorat.shop/acadima/uploads/training/';

  static const String trainingUploadFolder = 'training';

  static String trainingVideoUrl(String videoCode) =>
      '$publicTrainingVideosBaseUrl$videoCode.mp4';

  /// احتياطي يعمل قبل نشر config.php المحدّث على السيرفر.
  static String trainingVideoFallbackUrl(String videoCode) =>
      '${publicMediaBaseUrl}tv_$videoCode.mp4';

  static List<String> trainingVideoUrls(String videoCode) => [
        // الرابط العامل حالياً على Hostinger (مجلد posts)
        trainingVideoFallbackUrl(videoCode),
        // المسار النهائي بعد نشر مجلد training على السيرفر
        trainingVideoUrl(videoCode),
      ];

  /// للتوافق — صور الملف الشخصية تُرفع تحت uploads/posts/ باسم profile_{uid}.jpg
  static const String publicProfileMediaBaseUrl =
      'https://tixorat.shop/acadima/uploads/posts/';
}
