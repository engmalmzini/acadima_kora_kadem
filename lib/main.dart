import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'app.dart';
import 'core/constants/position_keys.dart';
import 'core/constants/training_levels.dart';
import 'firebase_options.dart';
import 'providers/locale_provider.dart';
import 'providers/training_provider.dart';
import 'services/local_training_progress_service.dart';
import 'services/fcm_service.dart';
import 'services/exercise_video_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  timeago.setLocaleMessages('ar', timeago.ArMessages());
  timeago.setLocaleMessages('en', timeago.EnMessages());
  timeago.setLocaleMessages('fr', timeago.FrMessages());
  timeago.setLocaleMessages('es', timeago.EsMessages());
  timeago.setLocaleMessages('de', timeago.DeMessages());
  timeago.setLocaleMessages('it', timeago.ItMessages());
  timeago.setLocaleMessages('tr', timeago.TrMessages());
  timeago.setLocaleMessages('pt', timeago.PtBrMessages());
  timeago.setLocaleMessages('zh', timeago.ZhCnMessages());
  timeago.setLocaleMessages('ko', timeago.KoMessages());
  timeago.setLocaleMessages('ja', timeago.JaMessages());
  timeago.setLocaleMessages('ru', timeago.RuMessages());
  timeago.setLocaleMessages('id', timeago.IdMessages());
  timeago.setLocaleMessages('hi', timeago.HiMessages());
  timeago.setLocaleMessages('vi', timeago.ViMessages());

  final firebaseReady = Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  final prefs = await SharedPreferences.getInstance();
  try {
    await firebaseReady.timeout(const Duration(seconds: 6));
  } catch (e) {
    debugPrint('Firebase init in main: $e');
  }

  final savedLocaleCode = prefs.getString(LocaleNotifier.storageKey);
  final systemLocale = WidgetsBinding.instance.platformDispatcher.locale;
  final preloadedLocale = LocaleNotifier.resolveInitialLocale(
    savedLocaleCode,
    systemLocale,
  );

  final onboardingComplete =
      prefs.getBool(OnboardingNotifier.storageKey) ?? false;
  final savedPosition = PositionKeys.normalize(
    prefs.getString(PositionNotifier.storageKey),
  );
  final savedLevel = prefs.getString(TrainingLevelNotifier.storageKey) ??
      TrainingLevels.defaultKey;

  // ترحيل البيانات القديمة وتنزيل الفيديوهات في الخلفية دون تعطيل ظهور السبلاش
  unawaited(() async {
    try {
      final localService = LocalTrainingProgressService();
      await localService.migrateLegacyProgressIfNeeded();
      await localService.migrateToPositionScopedProgress(savedPosition);
    } catch (_) {}
  }());

  unawaited(
    Future<void>.delayed(const Duration(seconds: 2), () {
      return ExerciseVideoService.startBackgroundPrefetch(
        arabicPosition: savedPosition,
        levelKey: savedLevel,
        currentDay: 1,
      );
    }),
  );

  runApp(
    ProviderScope(
      overrides: [
        localeProvider.overrideWith(
          (ref) => LocaleNotifier.preloaded(preloadedLocale),
        ),
        onboardingCompleteProvider.overrideWith(
          (ref) => OnboardingNotifier.preloaded(onboardingComplete),
        ),
        positionProvider.overrideWith(
          (ref) => PositionNotifier.preloaded(savedPosition),
        ),
        trainingLevelProvider.overrideWith(
          (ref) => TrainingLevelNotifier.preloaded(savedLevel),
        ),
      ],
      child: const App(),
    ),
  );

  // لا نحجب runApp — FCM يعمل في الخلفية بعد فتح الواجهة
  unawaited(FcmService.initialize());
  unawaited(ExerciseVideoService.init());
}
