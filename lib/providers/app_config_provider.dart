import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/app_remote_config.dart';
import '../models/app_config_model.dart';
import '../services/admob_service.dart';
import '../services/firestore_service.dart';
import 'admin_session_provider.dart';

final appConfigProvider =
    StateNotifierProvider<AppConfigNotifier, AppConfigModel>((ref) {
  return AppConfigNotifier(FirestoreService());
});

/// للتوافق مع الشاشات التي تعتمد على حالة الإعلانات فقط.
final appAdsConfigProvider = Provider<bool>((ref) {
  return ref.watch(appConfigProvider).adsEnabled;
});

class AppConfigNotifier extends StateNotifier<AppConfigModel> {
  AppConfigNotifier(this._firestore) : super(AppConfigModel.defaults) {
    _listen();
  }

  final FirestoreService _firestore;

  void _listen() {
    _firestore.watchAppConfig().listen(
      (config) {
        _applyRemote(config);
        state = config;
      },
      onError: (_) {
        // عند فشل الشبكة نُبقي آخر حالة معروفة
      },
    );
  }

  void _applyRemote(AppConfigModel config) {
    AppRemoteConfig.adsEnabled = config.adsEnabled;
    AppRemoteConfig.appDisabled = config.appDisabled;
    AdMobService.syncAdsState();
  }

  Future<void> setAdsEnabled(bool enabled) async {
    await _firestore.setAdsEnabled(enabled);
    final next = state.copyWith(adsEnabled: enabled);
    state = next;
    _applyRemote(next);
  }

  Future<void> setAppDisabled(bool disabled) async {
    await _firestore.setAppDisabled(disabled);
    final next = state.copyWith(appDisabled: disabled);
    state = next;
    _applyRemote(next);
  }
}

/// يُحدَّث عند تسجيل دخول الأدمن لتطبيق تغيير الإعدادات فوراً على الجهاز الحالي.
final appAdsRemoteRefreshProvider = Provider<void>((ref) {
  ref.watch(adminSessionProvider);
  ref.listen<AppConfigModel>(appConfigProvider, (_, __) {});
});
