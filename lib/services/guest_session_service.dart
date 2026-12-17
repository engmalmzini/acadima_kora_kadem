import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/local_guest_profile.dart';

/// يتتبع حوار المشاركة الأول وملف الضيف المحلي (بدون Firebase Auth).
class GuestSessionService {
  static const introCompleteKey = 'guest_participation_intro_v1';
  static const localProfileKey = 'guest_local_profile_v1';

  Future<bool> get hasCompletedIntro async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(introCompleteKey) ?? false;
  }

  Future<void> markIntroComplete() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(introCompleteKey, true);
  }

  Future<bool> get hasLocalGuestProfile async {
    return (await getLocalGuestProfile()) != null;
  }

  Future<LocalGuestProfile?> getLocalGuestProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(localProfileKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return LocalGuestProfile.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> saveLocalGuestProfile(LocalGuestProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(localProfileKey, jsonEncode(profile.toJson()));
  }

  Future<void> clearLocalGuestProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(localProfileKey);
  }
}
