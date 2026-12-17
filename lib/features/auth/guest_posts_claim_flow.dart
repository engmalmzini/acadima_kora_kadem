import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../models/post_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/guest_post_provider.dart';
import 'widgets/guest_posts_claim_dialog.dart';

/// بعد تسجيل الدخول أو إنشاء حساب: يسأل المستخدم عن ربط منشورات الضيف إن وُجدت.
Future<void> runGuestPostsClaimFlowIfNeeded({
  required WidgetRef ref,
  required BuildContext context,
  bool navigateHome = true,
  String? navigateTo,
}) async {
  void goNext() {
    if (!context.mounted) return;
    final route = navigateTo ?? (navigateHome ? '/home' : null);
    if (route != null) context.go(route);
  }

  try {
    final auth = ref.read(authServiceProvider).currentUser;
    if (auth == null) {
      goNext();
      return;
    }

    final guestService = ref.read(guestPostServiceProvider);
    final firestore = ref.read(firestoreServiceProvider);
    final deviceId = await guestService.getOrCreateDeviceId();
    final localPostIds = await guestService.getLocalGuestPostIds();

    if (localPostIds.isEmpty) {
      final authUser = ref.read(authServiceProvider).currentUser;
      if (authUser != null) {
        await firestore.mergeUserFields(authUser.uid, {'guestDeviceId': deviceId});
      }
      goNext();
      return;
    }

    var user = ref.read(currentUserProvider).value;
    user ??= await firestore.getUser(auth.uid);
    if (user == null) {
      goNext();
      return;
    }

    if (user.guestDeviceId != deviceId) {
      await firestore.mergeUserFields(auth.uid, {'guestDeviceId': deviceId});
    }

    final unclaimed = await firestore.getUnclaimedGuestPosts(
      deviceId,
      localPostIds: localPostIds,
    );
    if (unclaimed.isEmpty) {
      await guestService.clearTrackedGuestPosts();
      goNext();
      return;
    }

    final localPref = await guestService.getLinkGuestPostsPreference();
    final decided = user.linkGuestPosts ?? localPref;

    if (decided == true) {
      await firestore.claimGuestPosts(
        deviceId: deviceId,
        localPostIds: localPostIds,
        uid: auth.uid,
        username: user.username,
        photoUrl: user.photoUrl,
      );
      await guestService.clearTrackedGuestPosts();
      goNext();
      return;
    }

    if (decided == false) {
      goNext();
      return;
    }

    if (!context.mounted) return;

    final link = await GuestPostsClaimDialog.show(
      context,
      postCount: unclaimed.length,
    );
    if (link == null) {
      goNext();
      return;
    }

    await guestService.setLinkGuestPostsPreference(link);
    await firestore.mergeUserFields(auth.uid, {
      'linkGuestPosts': link,
      'guestDeviceId': deviceId,
    });

    if (link) {
      await firestore.claimGuestPosts(
        deviceId: deviceId,
        localPostIds: localPostIds,
        uid: auth.uid,
        username: user.username,
        photoUrl: user.photoUrl,
      );
      await guestService.clearTrackedGuestPosts();
      if (context.mounted) {
        final l10n = context.l10n;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            content: Text(l10n.guestPostsLinked(unclaimed.length)),
          ),
        );
      }
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(context.l10n.guestPostsKeptAnonymous),
        ),
      );
    }

    goNext();
  } catch (e, st) {
    debugPrint('runGuestPostsClaimFlowIfNeeded: $e\n$st');
    goNext();
  }
}

/// ربط أو إلغاء ربط منشورات الضيف من الإعدادات.
Future<void> setGuestPostsLinkPreference({
  required WidgetRef ref,
  required bool link,
}) async {
  final auth = ref.read(authServiceProvider).currentUser;
  if (auth == null) return;

  final guestService = ref.read(guestPostServiceProvider);
  final firestore = ref.read(firestoreServiceProvider);
  final deviceId = await guestService.getOrCreateDeviceId();
  final localPostIds = await guestService.getLocalGuestPostIds();

  var user = ref.read(currentUserProvider).value;
  user ??= await firestore.getUser(auth.uid);
  if (user == null) return;

  await guestService.setLinkGuestPostsPreference(link);
  await firestore.mergeUserFields(auth.uid, {
    'linkGuestPosts': link,
    'guestDeviceId': deviceId,
  });

  if (link) {
    await firestore.claimGuestPosts(
      deviceId: deviceId,
      localPostIds: localPostIds,
      uid: auth.uid,
      username: user.username,
      photoUrl: user.photoUrl,
    );
    await guestService.clearTrackedGuestPosts();
  }
}

Future<int> countUnclaimedGuestPosts(WidgetRef ref) async {
  final guestService = ref.read(guestPostServiceProvider);
  final localPostIds = await guestService.getLocalGuestPostIds();
  if (localPostIds.isEmpty) return 0;

  final deviceId = await guestService.getOrCreateDeviceId();
  final posts = await ref.read(firestoreServiceProvider).getUnclaimedGuestPosts(
        deviceId,
        localPostIds: localPostIds,
      );
  return posts.length;
}

Future<bool> canEditGuestPost(WidgetRef ref, PostModel post) async {
  if (!post.isGuest || post.guestDeviceId == null) return false;
  final deviceId =
      await ref.read(guestPostServiceProvider).getOrCreateDeviceId();
  return post.guestDeviceId == deviceId;
}
