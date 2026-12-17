import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../services/account_reset_service.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import 'guest_post_provider.dart';
import 'guest_session_provider.dart';
import 'guest_provider.dart';
import 'training_provider.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

final firestoreServiceProvider =
    Provider<FirestoreService>((ref) => FirestoreService());

final accountResetServiceProvider = Provider<AccountResetService>((ref) {
  return AccountResetService(
    auth: ref.read(authServiceProvider),
    firestore: ref.read(firestoreServiceProvider),
    guestSession: ref.read(guestSessionServiceProvider),
    guestPost: ref.read(guestPostServiceProvider),
  );
});

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

final currentUserProvider = StreamProvider<UserModel?>((ref) {
  final authService = ref.watch(authServiceProvider);
  final firestore = ref.watch(firestoreServiceProvider);
  return authService.authStateChanges.asyncExpand((user) {
    if (user == null) return Stream.value(null);
    return firestore.watchUser(user.uid);
  });
});

final isAdminProvider = Provider<bool>((ref) {
  final user = ref.watch(currentUserProvider);
  return user.when(
    data: (u) => u?.isAdmin ?? false,
    loading: () => false,
    error: (_, __) => false,
  );
});

/// تسجيل خروج كامل: Firebase + Google + مسح ذاكرة المزوّدات.
Future<void> performAppLogout(WidgetRef ref) async {
  await ref.read(authServiceProvider).logout();
  ref.invalidate(authStateProvider);
  ref.invalidate(currentUserProvider);
}

/// حذف الحساب/الملف الشخصي وإعادة التطبيق من البداية مع الإبقاء على تقدم التدريب المحلي.
Future<void> performAccountDeletion(WidgetRef ref) async {
  final service = ref.read(accountResetServiceProvider);

  await service.deleteRemoteAccountIfAny();
  await service.clearLocalProfileState();

  await ref.read(onboardingCompleteProvider.notifier).reset();
  await ref.read(positionProvider.notifier).reset();
  await ref.read(trainingLevelProvider.notifier).reset();
  ref.read(guestIdentityProvider.notifier).clear();

  ref.invalidate(authStateProvider);
  ref.invalidate(currentUserProvider);
}
