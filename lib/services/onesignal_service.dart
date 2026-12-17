/// Legacy OneSignal wrapper — disabled while using Firebase Cloud Messaging.
/// Kept so old imports/docs do not break; do not initialize alongside FCM.
abstract final class OneSignalService {
  static bool get isSupported => false;

  static Future<void> initialize() async {}

  static Future<bool> requestPermission() async => false;
}
