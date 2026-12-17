/// بيانات دخول الأدمن — غيّر كلمة المرور قبل النشر.
abstract final class AdminConfig {
  static const String username = 'acadima_admin';
  static const String password = 'Acadima@Admin2026';

  /// حساب Firebase خفي للأدمن (أنشئه مرة واحدة في Firebase Auth بنفس كلمة المرور).
  static const String firebaseEmail = 'acadima.admin@footballacadime.app';

  static const String localSessionToken = '__local_admin_session__';

  /// الكود السري في مربع بحث الشاشة البيضاء لفتح لوحة التحكم.
  static const String accessCode = 'acadima05975';

  static const String configCollection = 'app_config';
  static const String configDocId = 'settings';
}

bool isAdminAccessCode(String input) {
  final cleaned = input
      .trim()
      .replaceAll(RegExp(r'[\u200e\u200f\u202a-\u202e]'), '')
      .toLowerCase();
  return cleaned == AdminConfig.accessCode.toLowerCase();
}
