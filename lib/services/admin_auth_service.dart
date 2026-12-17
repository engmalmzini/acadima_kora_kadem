import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/admin_config.dart';
import 'admin_api_service.dart';

enum AdminSessionMode { none, api, firebase }

/// مصادقة الأدمن: API الاستضافة أولاً، ثم Firebase خلفياً إن تعذّر الاتصال.
class AdminAuthService {
  AdminAuthService({AdminApiService? api}) : _api = api ?? AdminApiService();

  final AdminApiService _api;
  static const _modeKey = 'admin_session_mode';

  Future<AdminSessionMode> get sessionMode async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_modeKey);
    return switch (raw) {
      'api' => AdminSessionMode.api,
      'firebase' => AdminSessionMode.firebase,
      _ => AdminSessionMode.none,
    };
  }

  Future<void> _setMode(AdminSessionMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _modeKey,
      switch (mode) {
        AdminSessionMode.api => 'api',
        AdminSessionMode.firebase => 'firebase',
        AdminSessionMode.none => '',
      },
    );
    if (mode == AdminSessionMode.none) {
      await prefs.remove(_modeKey);
    }
  }

  bool _isAdminUsername(String username) =>
      username.trim().toLowerCase() == AdminConfig.username.toLowerCase();

  Future<bool> hasSession() async {
    final mode = await sessionMode;
    if (mode == AdminSessionMode.api && await _api.hasSession()) {
      return true;
    }
    if (mode == AdminSessionMode.firebase) {
      final user = FirebaseAuth.instance.currentUser;
      return user?.email?.toLowerCase() ==
          AdminConfig.firebaseEmail.toLowerCase();
    }
    return false;
  }

  Future<void> login(String username, String password) async {
    if (!_isAdminUsername(username)) {
      throw AdminApiException('not_admin');
    }
    if (password != AdminConfig.password) {
      throw AdminApiException('invalid_credentials');
    }

    var apiOk = false;
    try {
      await _api.login(username, password);
      apiOk = true;
      await _setMode(AdminSessionMode.api);
    } catch (_) {
      // الاستضافة غير متاحة — نستخدم Firebase خلفياً
    }

    try {
      await _ensureFirebaseAdmin(password);
      if (!apiOk) {
        await _api.saveToken(AdminConfig.localSessionToken);
        await _setMode(AdminSessionMode.firebase);
      }
    } catch (e) {
      if (!apiOk) rethrow;
    }
  }

  Future<void> _ensureFirebaseAdmin(String password) async {
    final auth = FirebaseAuth.instance;
    final current = auth.currentUser;
    if (current?.email?.toLowerCase() !=
        AdminConfig.firebaseEmail.toLowerCase()) {
      await auth.signInWithEmailAndPassword(
        email: AdminConfig.firebaseEmail,
        password: password,
      );
    }
    final user = auth.currentUser;
    if (user == null) return;
    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      'uid': user.uid,
      'email': AdminConfig.firebaseEmail,
      'username': AdminConfig.username,
      'displayName': 'Admin',
      'isAdmin': true,
      'position': 'midfielder',
      'rank': '',
      'rankPoints': 0,
    }, SetOptions(merge: true));
  }

  Future<void> logout() async {
    final mode = await sessionMode;
    if (mode == AdminSessionMode.firebase) {
      final user = FirebaseAuth.instance.currentUser;
      if (user?.email?.toLowerCase() ==
          AdminConfig.firebaseEmail.toLowerCase()) {
        await FirebaseAuth.instance.signOut();
      }
    }
    await _api.logout();
    await _setMode(AdminSessionMode.none);
  }

  Future<bool> usesRemoteApi() async {
    final mode = await sessionMode;
    return mode == AdminSessionMode.api && await _api.hasSession();
  }
}
