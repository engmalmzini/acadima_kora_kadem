import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

/// يحفظ معرّف الجهاز ومنشورات الضيف محلياً لربطها اختيارياً بالحساب.
class GuestPostService {
  static const deviceIdKey = 'guest_device_id';
  static const localPostIdsKey = 'guest_post_ids';
  static const linkGuestPostsKey = 'link_guest_posts';

  Future<String> getOrCreateDeviceId() async {
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getString(deviceIdKey);
    if (existing != null && existing.isNotEmpty) return existing;

    final id = const Uuid().v4();
    await prefs.setString(deviceIdKey, id);
    return id;
  }

  Future<List<String>> getLocalGuestPostIds() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(localPostIdsKey);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((e) => e.toString()).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> trackGuestPost(String postId) async {
    final prefs = await SharedPreferences.getInstance();
    final ids = await getLocalGuestPostIds();
    if (!ids.contains(postId)) {
      ids.add(postId);
      await prefs.setString(localPostIdsKey, jsonEncode(ids));
    }
  }

  Future<void> clearTrackedGuestPosts() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(localPostIdsKey);
  }

  Future<bool?> getLinkGuestPostsPreference() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(linkGuestPostsKey)) return null;
    return prefs.getBool(linkGuestPostsKey);
  }

  Future<void> setLinkGuestPostsPreference(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(linkGuestPostsKey, value);
  }
}
