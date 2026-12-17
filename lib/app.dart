import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/constants/app_remote_config.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/admin/app_disabled_screen.dart';
import 'l10n/app_localizations.dart';
import 'models/app_config_model.dart';
import 'providers/app_config_provider.dart';
import 'providers/locale_provider.dart';
import 'providers/training_provider.dart';
import 'services/admob_service.dart';
import 'services/exercise_video_service.dart';
import 'services/fcm_service.dart';
import 'providers/auth_provider.dart';

class App extends ConsumerStatefulWidget {
  const App({super.key});

  @override
  ConsumerState<App> createState() => _AppState();
}

class _AppState extends ConsumerState<App> {
  @override
  void initState() {
    super.initState();
    // ابدأ تنزيل الفيديوهات فوراً — لا تنتظر إذن الإشعارات
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future<void>.delayed(const Duration(seconds: 2), () {
        if (!mounted) return;
        _startSilentVideoPrefetch();
      });
    });
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await FcmService.requestPermission();
      if (!mounted) return;
      final lang = ref.read(localeProvider).languageCode;
      await FcmService.syncLanguageTopic(lang);
      if (!AppRemoteConfig.adsEnabled || AppRemoteConfig.appDisabled) return;
      await Future<void>.delayed(const Duration(milliseconds: 800));
      if (!mounted) return;
      AdMobService.initialize();
    });
  }

  void _startSilentVideoPrefetch() {
    final position = ref.read(positionProvider);
    final level = ref.read(trainingLevelProvider);
    final day = ref.read(currentDayProvider);
    debugPrint(
      '[ExerciseVideo] طلب تنزيل عند فتح التطبيق — مركز=$position يوم=$day',
    );
    unawaited(
      ExerciseVideoService.startBackgroundPrefetch(
        arabicPosition: position,
        levelKey: level,
        currentDay: day,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(appConfigProvider);
    ref.listen(authStateProvider, (previous, next) {
      next.whenData((user) {
        unawaited(FcmService.bindUser(user?.uid));
      });
    });
    ref.listen(localeProvider, (previous, next) {
      unawaited(FcmService.syncLanguageTopic(next.languageCode));
      final uid = ref.read(authStateProvider).value?.uid;
      if (uid != null) {
        unawaited(
          ref.read(firestoreServiceProvider).updateUser(uid, {
            'preferredLanguage': next.languageCode,
          }),
        );
      }
    });
    ref.listen(positionProvider, (_, next) => _startSilentVideoPrefetch());
    ref.listen(trainingLevelProvider, (_, next) => _startSilentVideoPrefetch());
    ref.listen<AppConfigModel>(appConfigProvider, (previous, next) {
      if (next.appDisabled || !next.adsEnabled) {
        AdMobService.hideBanner();
      }
      if (!next.appDisabled && next.adsEnabled) {
        AdMobService.syncAdsState();
      }
    });

    final router = ref.watch(routerProvider);
    FcmService.attachRouter(router);
    final locale = ref.watch(localeProvider);
    final l10n = AppLocalizations.forLanguage(locale.languageCode);
    final appConfig = ref.watch(appConfigProvider);

    if (appConfig.appDisabled) {
      return AppDisabledScreen(key: ValueKey(locale.languageCode));
    }

    return MaterialApp.router(
      title: l10n.appName,
      debugShowCheckedModeBanner: false,
      locale: locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('ar'),
        Locale('en'),
        Locale('fr'),
        Locale('es'),
        Locale('de'),
        Locale('it'),
        Locale('tr'),
        Locale('pt'),
        Locale('zh'),
        Locale('ko'),
        Locale('ja'),
        Locale('ru'),
        Locale('id'),
        Locale('hi'),
        Locale('vi'),
      ],
      builder: (context, child) {
        AppLocalizations.updateOverlay(locale);
        return Directionality(
          textDirection:
              locale.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
          child: child!,
        );
      },
      theme: AppTheme.darkTheme,
      routerConfig: router,
    );
  }
}
