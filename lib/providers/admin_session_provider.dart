import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/admin_auth_service.dart';

final adminAuthServiceProvider = Provider<AdminAuthService>((ref) {
  return AdminAuthService();
});

final adminSessionProvider =
    StateNotifierProvider<AdminSessionNotifier, AsyncValue<bool>>((ref) {
  return AdminSessionNotifier(ref.read(adminAuthServiceProvider));
});

class AdminSessionNotifier extends StateNotifier<AsyncValue<bool>> {
  AdminSessionNotifier(this._auth) : super(const AsyncValue.loading()) {
    _restore();
  }

  final AdminAuthService _auth;

  Future<void> _restore() async {
    state = AsyncValue.data(await _auth.hasSession());
  }

  Future<void> login(String username, String password) async {
    state = const AsyncValue.loading();
    try {
      await _auth.login(username, password);
      state = const AsyncValue.data(true);
    } catch (e) {
      state = const AsyncValue.data(false);
      rethrow;
    }
  }

  Future<void> logout() async {
    await _auth.logout();
    state = const AsyncValue.data(false);
  }
}
