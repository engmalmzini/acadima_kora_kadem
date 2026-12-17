import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/hostinger_config.dart';
import '../models/admin_queue_model.dart';
import '../models/post_model.dart';
import '../models/user_model.dart';

class AdminApiException implements Exception {
  AdminApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class AdminApiService {
  static const _tokenKey = 'admin_session_token';

  Future<String?> getStoredToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<void> saveToken(String? token) async {
    final prefs = await SharedPreferences.getInstance();
    if (token == null || token.isEmpty) {
      await prefs.remove(_tokenKey);
      return;
    }
    await prefs.setString(_tokenKey, token);
  }

  Future<bool> hasSession() async {
    final token = await getStoredToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> logout() => saveToken(null);

  Future<Map<String, dynamic>> _post(
    Map<String, dynamic> body, {
    bool auth = true,
  }) async {
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (auth) {
      final token = await getStoredToken();
      if (token == null || token.isEmpty) {
        throw AdminApiException('not_authenticated');
      }
      headers['X-Admin-Token'] = token;
    }

    final response = await http
        .post(
          Uri.parse(HostingerConfig.adminEndpoint),
          headers: headers,
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 25));

    Map<String, dynamic> data = {};
    try {
      data = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {}

    if (response.statusCode >= 400 || data['ok'] != true) {
      throw AdminApiException(
        data['error']?.toString() ?? 'request_failed',
        statusCode: response.statusCode,
      );
    }

    return data;
  }

  Future<void> login(String username, String password) async {
    final data = await _post(
      {
        'action': 'login',
        'username': username.trim(),
        'password': password,
      },
      auth: false,
    );
    final token = data['token'] as String?;
    if (token == null || token.isEmpty) {
      throw AdminApiException('missing_token');
    }
    await saveToken(token);
  }

  Future<bool> fetchAdsEnabled() async {
    final response = await http
        .get(Uri.parse(HostingerConfig.appConfigEndpoint))
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) return true;
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (data['ok'] != true) return true;
    return data['adsEnabled'] as bool? ?? true;
  }

  Future<bool> setAdsEnabled(bool enabled) async {
    final data = await _post({
      'action': 'set_ads_enabled',
      'adsEnabled': enabled,
    });
    return data['adsEnabled'] as bool? ?? enabled;
  }

  Future<List<PostModel>> listPosts() async {
    final data = await _post({'action': 'list_posts'});
    final raw = data['posts'] as List<dynamic>? ?? [];
    return raw
        .map((e) => PostModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<PostModel?> getPost(String postId) async {
    final data = await _post({'action': 'get_post', 'postId': postId});
    final raw = data['post'];
    if (raw == null) return null;
    return PostModel.fromJson(Map<String, dynamic>.from(raw as Map));
  }

  Future<void> updatePost(String postId, Map<String, dynamic> fields) async {
    await _post({
      'action': 'update_post',
      'postId': postId,
      'fields': fields,
    });
  }

  Future<void> deletePost(String postId) async {
    await _post({'action': 'delete_post', 'postId': postId});
  }

  Future<void> approvePost(String postId) async {
    await _post({'action': 'approve_post', 'postId': postId});
  }

  Future<List<UserModel>> listUsers() async {
    final data = await _post({'action': 'list_users'});
    final raw = data['users'] as List<dynamic>? ?? [];
    return raw
        .map((e) => UserModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<UserModel?> getUser(String uid) async {
    final data = await _post({'action': 'get_user', 'uid': uid});
    final raw = data['user'];
    if (raw == null) return null;
    return UserModel.fromJson(Map<String, dynamic>.from(raw as Map));
  }

  Future<void> updateUser(String uid, Map<String, dynamic> fields) async {
    await _post({
      'action': 'update_user',
      'uid': uid,
      'fields': fields,
    });
  }

  Future<void> suspendUser(String uid, {String? reason}) async {
    await _post({
      'action': 'suspend_user',
      'uid': uid,
      if (reason != null) 'reason': reason,
    });
  }

  Future<void> liftSuspension(String uid) async {
    await _post({'action': 'lift_suspension', 'uid': uid});
  }

  Future<List<AdminQueueItem>> listQueue() async {
    final data = await _post({'action': 'list_queue'});
    final raw = data['items'] as List<dynamic>? ?? [];
    return raw
        .map((e) => AdminQueueItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }
}
