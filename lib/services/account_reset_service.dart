import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/training_provider.dart';
import 'auth_service.dart';
import 'firestore_service.dart';
import 'guest_post_service.dart';
import 'guest_session_service.dart';

/// حذف الحساب/الملف الشخصي مع الإبقاء على تقدم التدريب المحلي على الجهاز.
class AccountResetService {
  AccountResetService({
    required AuthService auth,
    required FirestoreService firestore,
    required GuestSessionService guestSession,
    required GuestPostService guestPost,
  })  : _auth = auth,
        _firestore = firestore,
        _guestSession = guestSession,
        _guestPost = guestPost;

  final AuthService _auth;
  final FirestoreService _firestore;
  final GuestSessionService _guestSession;
  final GuestPostService _guestPost;

  Future<void> clearLocalProfileState() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(OnboardingNotifier.storageKey);
    await prefs.remove(PositionNotifier.storageKey);
    await prefs.remove(TrainingLevelNotifier.storageKey);

    await _guestSession.clearLocalGuestProfile();
    await prefs.remove(GuestSessionService.introCompleteKey);
    await prefs.remove(GuestPostService.linkGuestPostsKey);
    await _guestPost.clearTrackedGuestPosts();
  }

  Future<void> deleteRemoteAccountIfAny() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      await _firestore.deleteUserAccountData(user.uid);
    } catch (_) {}

    try {
      await user.delete();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') rethrow;
    }

    await _auth.logout();
  }
}
