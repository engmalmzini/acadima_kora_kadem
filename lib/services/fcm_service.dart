import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart' hide Priority;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:go_router/go_router.dart';

import '../firebase_options.dart';

/// Topic لإشعارات الأكاديمية العامة (كل المستخدمين).
const String kFcmTopicAllUsers = 'all_users';

/// Topic حسب لغة التطبيق: `lang_ar`, `lang_en`, ...
String fcmLanguageTopic(String languageCode) =>
    'lang_${languageCode.toLowerCase()}';

/// Topic شخصي لكل مستخدم: `user_{uid}` — لإشعارات التفاعل.
String fcmUserTopic(String uid) => 'user_$uid';

const String kFcmAndroidChannelId = 'acadima_general';
const String kFcmAndroidChannelName = 'Academy notifications';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (_) {}
  debugPrint(
    'FCM background: ${message.messageId} ${message.notification?.title}',
  );
}

/// Firebase Cloud Messaging — Push + عرض الإشعار والتطبيق في المقدمة.
///
/// عند الضغط على إشعار التفاعل يُفتح `data.route` مثل `/post/{id}` أو `/user/{uid}`.
abstract final class FcmService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  static bool _initialized = false;
  static Completer<void>? _initCompleter;
  static bool _localReady = false;

  static const Duration _fcmStepTimeout = Duration(seconds: 8);
  static String? _currentToken;
  static String? _boundUid;
  static String? _boundLanguageCode;
  static String? _boundUserTopicUid;
  static StreamSubscription<String>? _tokenSub;
  static StreamSubscription<RemoteMessage>? _openSub;
  static StreamSubscription<RemoteMessage>? _foregroundSub;

  static GoRouter? _router;
  static String? _pendingRoute;
  static bool _handlingOpen = false;
  static bool _routerListening = false;
  static int _localNotifId = 1000;

  static bool get isSupported =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  static String? get currentToken => _currentToken;

  /// يربط GoRouter بعد جاهزية الواجهة لمعالجة الضغط على الإشعار.
  static void attachRouter(GoRouter router) {
    if (_router == router && _routerListening) return;
    if (_router != null && _routerListening) {
      _router!.routerDelegate.removeListener(_onRouterChanged);
      _routerListening = false;
    }
    _router = router;
    router.routerDelegate.addListener(_onRouterChanged);
    _routerListening = true;
  }

  static void _onRouterChanged() {
    final path = _router?.routerDelegate.currentConfiguration.uri.path;
    if (path == null) return;
    if (path == '/home' ||
        path == '/community' ||
        path == '/profile' ||
        path == '/settings') {
      final pending = _pendingRoute;
      if (pending == null || pending.isEmpty) return;
      _pendingRoute = null;
      _navigateNow(pending);
    }
  }

  /// يستهلك مساراً معلّقاً من فتح التطبيق عبر إشعار (cold start).
  static String? takePendingRoute() {
    final route = _pendingRoute;
    _pendingRoute = null;
    return route;
  }

  /// يستخرج مسار التنقّل من بيانات الإشعار.
  static String? resolveRoute(RemoteMessage message) {
    final data = message.data;
    final route = (data['route'] ?? '').trim();
    if (route.startsWith('/')) return route;

    final postId = (data['postId'] ?? '').trim();
    if (postId.isNotEmpty) return '/post/$postId';

    final type = (data['type'] ?? '').trim();
    final uid = (data['uid'] ?? data['userId'] ?? data['actorUid'] ?? '')
        .trim();
    if (type == 'follow' && uid.isNotEmpty) return '/user/$uid';
    if (uid.isNotEmpty && type.isEmpty) return '/user/$uid';

    return null;
  }

  static void _queueOrNavigate(String route, {required bool fromColdStart}) {
    if (fromColdStart || _router == null) {
      _pendingRoute = route;
      return;
    }
    _navigateNow(route);
  }

  static void _navigateNow(String route) {
    final router = _router;
    if (router == null) {
      _pendingRoute = route;
      return;
    }
    if (_handlingOpen) return;
    _handlingOpen = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      try {
        final current = router.routerDelegate.currentConfiguration.uri.path;
        if (current == route) return;
        router.push(route);
        debugPrint('FCM navigated to $route');
      } catch (e, st) {
        debugPrint('FCM navigate failed: $e\n$st');
        _pendingRoute = route;
      } finally {
        _handlingOpen = false;
      }
    });
  }

  static void _handleOpenedMessage(
    RemoteMessage message, {
    required bool fromColdStart,
  }) {
    debugPrint('FCM opened: ${message.data}');
    final route = resolveRoute(message);
    if (route == null || route.isEmpty) return;
    _queueOrNavigate(route, fromColdStart: fromColdStart);
  }

  static void _onLocalNotificationTap(NotificationResponse response) {
    final payload = response.payload;
    if (payload == null || payload.isEmpty) return;
    try {
      final decoded = jsonDecode(payload);
      if (decoded is Map) {
        final route = (decoded['route'] ?? '').toString().trim();
        if (route.startsWith('/')) {
          _queueOrNavigate(route, fromColdStart: false);
          return;
        }
      }
    } catch (_) {}
    if (payload.startsWith('/')) {
      _queueOrNavigate(payload, fromColdStart: false);
    }
  }

  static Future<void> _initLocalNotifications() async {
    if (_localReady || !isSupported) return;

    try {
      const androidInit = AndroidInitializationSettings(
        '@drawable/ic_stat_onesignal_default',
      );
      const iosInit = DarwinInitializationSettings();
      const initSettings = InitializationSettings(
        android: androidInit,
        iOS: iosInit,
      );

      await _local
          .initialize(
            settings: initSettings,
            onDidReceiveNotificationResponse: _onLocalNotificationTap,
          )
          .timeout(_fcmStepTimeout);

      final androidPlugin = _local.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin
          ?.createNotificationChannel(
            const AndroidNotificationChannel(
              kFcmAndroidChannelId,
              kFcmAndroidChannelName,
              description: 'Training reminders and academy updates',
              importance: Importance.high,
            ),
          )
          .timeout(_fcmStepTimeout);

      _localReady = true;
    } on TimeoutException {
      debugPrint('FCM local notifications init timed out');
    } catch (e, st) {
      debugPrint('FCM local notifications init failed: $e\n$st');
    }
  }

  static Future<void> _showForegroundNotification(RemoteMessage message) async {
    final notification = message.notification;
    final title = (notification?.title ?? message.data['title'] ?? '').trim();
    final body = (notification?.body ?? message.data['body'] ?? '').trim();
    if (title.isEmpty && body.isEmpty) return;

    await _initLocalNotifications();
    if (!_localReady) return;

    final route = resolveRoute(message);
    final payload = jsonEncode({
      'route': ?route,
      'type': message.data['type'] ?? '',
    });

    await _local.show(
      id: _localNotifId++,
      title: title.isEmpty ? 'Academy' : title,
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          kFcmAndroidChannelId,
          kFcmAndroidChannelName,
          channelDescription: 'Training reminders and academy updates',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@drawable/ic_stat_onesignal_default',
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: payload,
    );
  }

  static Future<void> initialize() async {
    if (!isSupported) return;
    if (_initialized) return;
    if (_initCompleter != null) return _initCompleter!.future;

    final completer = Completer<void>();
    _initCompleter = completer;

    try {
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      try {
        await _messaging
            .setForegroundNotificationPresentationOptions(
              alert: true,
              badge: true,
              sound: true,
            )
            .timeout(_fcmStepTimeout);
      } on TimeoutException {
        debugPrint('FCM setForegroundNotificationPresentationOptions timed out');
      }

      await _initLocalNotifications();

      _foregroundSub ??= FirebaseMessaging.onMessage.listen((message) {
        debugPrint(
          'FCM foreground: ${message.notification?.title} ${message.data}',
        );
        unawaited(_showForegroundNotification(message));
      });
      _openSub ??= FirebaseMessaging.onMessageOpenedApp.listen((message) {
        _handleOpenedMessage(message, fromColdStart: false);
      });

      try {
        final initial = await _messaging
            .getInitialMessage()
            .timeout(_fcmStepTimeout);
        if (initial != null) {
          _handleOpenedMessage(initial, fromColdStart: true);
        }
      } on TimeoutException {
        debugPrint('FCM getInitialMessage timed out');
      } catch (e, st) {
        debugPrint('FCM getInitialMessage failed: $e\n$st');
      }

      _tokenSub ??= _messaging.onTokenRefresh.listen((token) async {
        _currentToken = token;
        await _subscribeBroadcast();
        if (_boundLanguageCode != null) {
          await syncLanguageTopic(_boundLanguageCode!);
        }
        final uid = FirebaseAuth.instance.currentUser?.uid;
        if (uid != null) await bindUser(uid);
      });

      try {
        _currentToken = await _messaging
            .getToken()
            .timeout(_fcmStepTimeout);
        debugPrint('FCM TOKEN: $_currentToken');
        debugPrint('FCM token ready: ${_currentToken != null}');
      } on TimeoutException {
        debugPrint('FCM getToken timed out');
      } catch (e, st) {
        debugPrint('FCM getToken failed: $e\n$st');
      }

      await _subscribeBroadcast();

      _initialized = true;
      debugPrint('FCM initialized');
      completer.complete();

      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        try {
          await bindUser(uid);
        } catch (e, st) {
          debugPrint('FCM bindUser on init failed: $e\n$st');
        }
      }
    } catch (e, st) {
      debugPrint('FCM initialize failed: $e\n$st');
      if (!completer.isCompleted) {
        completer.completeError(e, st);
      }
      _initCompleter = null;
      rethrow;
    }
  }

  static Future<bool> requestPermission() async {
    if (!_initialized && isSupported) {
      await initialize();
    }
    if (!isSupported) return false;

    try {
      final settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      final ok =
          settings.authorizationStatus == AuthorizationStatus.authorized ||
              settings.authorizationStatus == AuthorizationStatus.provisional;

      if (ok) {
        _currentToken ??= await _messaging.getToken();
        await _subscribeBroadcast();
        final uid = FirebaseAuth.instance.currentUser?.uid;
        if (uid != null) {
          await bindUser(uid);
        }
      }
      return ok;
    } catch (e, st) {
      debugPrint('FCM requestPermission failed: $e\n$st');
      return false;
    }
  }

  static Future<void> bindUser(String? uid) async {
    if (!isSupported) return;
    if (!_initialized) await initialize();

    final token = _currentToken ??
        await _messaging.getToken().timeout(_fcmStepTimeout, onTimeout: () => null);
    _currentToken = token;

    if (_boundUid != null && _boundUid != uid && token != null) {
      await _deleteTokenForUser(_boundUid!, token);
    }

    await _syncUserTopic(uid);

    _boundUid = uid;
    if (uid != null && token != null) {
      await _saveTokenForUser(uid, token);
    }
    await _subscribeBroadcast();
  }

  static Future<void> onUserSignedOut() async {
    final uid = _boundUid ?? FirebaseAuth.instance.currentUser?.uid;
    final token = _currentToken;
    if (uid != null && token != null) {
      await _deleteTokenForUser(uid, token);
    }
    await _syncUserTopic(null);
    _boundUid = null;
  }

  static Future<void> _syncUserTopic(String? uid) async {
    final previous = _boundUserTopicUid;
    if (previous != null && previous != uid) {
      try {
        await _messaging
            .unsubscribeFromTopic(fcmUserTopic(previous))
            .timeout(_fcmStepTimeout);
        debugPrint('FCM unsubscribed from ${fcmUserTopic(previous)}');
      } on TimeoutException {
        debugPrint('FCM user topic unsubscribe timed out');
      } catch (e, st) {
        debugPrint('FCM user topic unsubscribe failed: $e\n$st');
      }
      _boundUserTopicUid = null;
    }

    if (uid == null || uid.isEmpty) return;
    if (_boundUserTopicUid == uid) return;

    try {
      await _messaging
          .subscribeToTopic(fcmUserTopic(uid))
          .timeout(_fcmStepTimeout);
      _boundUserTopicUid = uid;
      debugPrint('FCM subscribed to ${fcmUserTopic(uid)}');
    } on TimeoutException {
      debugPrint('FCM user topic subscribe timed out');
    } catch (e, st) {
      debugPrint('FCM user topic subscribe failed: $e\n$st');
    }
  }

  /// اشترك في Topic لغة التطبيق (مثل lang_ar) وألغِ اللغة السابقة.
  static Future<void> syncLanguageTopic(String languageCode) async {
    if (!isSupported) return;
    if (!_initialized) await initialize();

    final code = languageCode.toLowerCase().trim();
    if (code.isEmpty) return;
    if (_boundLanguageCode == code) return;

    final previous = _boundLanguageCode;
    if (previous != null && previous != code) {
      try {
        await _messaging.unsubscribeFromTopic(fcmLanguageTopic(previous));
        debugPrint('FCM unsubscribed from ${fcmLanguageTopic(previous)}');
      } catch (e, st) {
        debugPrint('FCM language unsubscribe failed: $e\n$st');
      }
    }

    try {
      await _messaging.subscribeToTopic(fcmLanguageTopic(code));
      _boundLanguageCode = code;
      debugPrint('FCM subscribed to ${fcmLanguageTopic(code)}');
    } catch (e, st) {
      debugPrint('FCM language subscribe failed: $e\n$st');
    }
  }

  static Future<void> _subscribeBroadcast() async {
    try {
      await _messaging
          .subscribeToTopic(kFcmTopicAllUsers)
          .timeout(_fcmStepTimeout);
      debugPrint('FCM subscribed to $kFcmTopicAllUsers');
    } on TimeoutException {
      debugPrint('FCM topic subscribe timed out ($kFcmTopicAllUsers)');
    } catch (e, st) {
      debugPrint('FCM topic subscribe failed: $e\n$st');
    }
  }

  static String _tokenDocId(String token) =>
      base64Url.encode(utf8.encode(token)).replaceAll('=', '');

  static Future<void> _saveTokenForUser(String uid, String token) async {
    try {
      await _db
          .collection('users')
          .doc(uid)
          .collection('fcm_tokens')
          .doc(_tokenDocId(token))
          .set({
        'token': token,
        'platform': Platform.isIOS ? 'ios' : 'android',
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e, st) {
      debugPrint('FCM save token failed: $e\n$st');
    }
  }

  static Future<void> _deleteTokenForUser(String uid, String token) async {
    try {
      await _db
          .collection('users')
          .doc(uid)
          .collection('fcm_tokens')
          .doc(_tokenDocId(token))
          .delete();
    } catch (e, st) {
      debugPrint('FCM delete token failed: $e\n$st');
    }
  }
}
