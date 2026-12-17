import 'dart:async';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/helpers.dart';
import '../../l10n/app_localizations.dart';
import '../../models/day_progress_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/guest_post_provider.dart';
import '../../providers/guest_provider.dart';
import '../../providers/guest_session_provider.dart';
import '../../providers/training_progress_provider.dart';
import '../../providers/training_provider.dart';
import '../../services/auth_service.dart';
import '../../services/fcm_service.dart';
import 'widgets/participation_dialogs.dart';

int rankPointsFromLocalProgress(TrainingProgressMap progress) {
  final completed =
      progress.days.values.where((d) => d.completedAt != null).length;
  return completed * Helpers.pointsForTrainingDay();
}

/// هل يمكن للمستخدم المشاركة (حساب كامل أو ضيف Firebase).
Future<bool> hasParticipationAccess(WidgetRef ref) async {
  final authService = ref.read(authServiceProvider);
  return authService.isSignedIn;
}

/// يضمن أن المستخدم مسجّل (حساب كامل أو ضيف Firebase مع uid للإشعارات).
Future<bool> ensureParticipationAccess(
  BuildContext context,
  WidgetRef ref,
) async {
  final authService = ref.read(authServiceProvider);

  if (authService.isSignedIn) {
    if (authService.isAnonymousGuest) {
      unawaited(
        _syncGuestRankIfNeeded(ref, authService).timeout(
          const Duration(seconds: 5),
          onTimeout: () {},
        ),
      );
      final uid = authService.currentUser?.uid;
      if (uid != null) unawaited(FcmService.bindUser(uid));
    }
    return true;
  }

  final guestSession = ref.read(guestSessionServiceProvider);
  final localProfile = await guestSession.getLocalGuestProfile();

  // ترقية ضيف محلي قديم → حساب Firebase Anonymous (uid + إشعارات).
  if (localProfile != null) {
    final upgraded = await _createFirebaseGuest(
      context: context,
      ref: ref,
      authService: authService,
      displayName: localProfile.displayName,
      photo: null,
      deviceId: localProfile.deviceId,
    );
    if (upgraded) {
      await guestSession.clearLocalGuestProfile();
      ref.read(guestIdentityProvider.notifier).clear();
      return true;
    }
    // إن فشل Firebase لا نُبقي ضيفاً محلياً صامتاً بدون إشعارات.
    return false;
  }

  if (await guestSession.hasCompletedIntro) {
    if (context.mounted) {
      _showAuthRequiredSnack(context);
    }
    return false;
  }

  if (!context.mounted) return false;

  final choice = await ParticipationDialogs.showIntro(context);
  if (!context.mounted) return false;

  if (choice == ParticipationChoice.login) {
    await guestSession.markIntroComplete();
    context.push('/login');
    return false;
  }
  if (choice != ParticipationChoice.guest) return false;

  final setup = await ParticipationDialogs.showGuestSetup(context);
  if (setup == null || !context.mounted) return false;

  final deviceId =
      await ref.read(guestPostServiceProvider).getOrCreateDeviceId();

  final created = await _createFirebaseGuest(
    context: context,
    ref: ref,
    authService: authService,
    displayName: setup.displayName,
    photo: setup.photo,
    deviceId: deviceId,
  );
  if (!created) return false;

  await guestSession.markIntroComplete();
  await guestSession.clearLocalGuestProfile();
  return true;
}

Future<bool> _createFirebaseGuest({
  required BuildContext context,
  required WidgetRef ref,
  required AuthService authService,
  required String displayName,
  required File? photo,
  required String deviceId,
}) async {
  final position = ref.read(positionProvider);
  final progress = ref.read(trainingProgressProvider);
  final rankPoints = rankPointsFromLocalProgress(progress);
  final rank = Helpers.calculateRank(rankPoints, AppLocalizations.current);

  try {
    await authService.createGuestAccount(
      displayName: displayName,
      photo: photo,
      position: position,
      rank: rank,
      rankPoints: rankPoints,
      guestDeviceId: deviceId,
    );
    ref.invalidate(authStateProvider);
    ref.invalidate(currentUserProvider);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.cardBackground,
          content: Text(context.l10n.guestCreated),
        ),
      );
    }
    return true;
  } on FirebaseAuthException catch (e) {
    if (context.mounted) {
      final msg = _isAnonymousAuthDisabled(e)
          ? context.l10n.guestAnonymousRequired
          : context.l10n.guestCreateFailed(e.message ?? e.code);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg)),
      );
    }
    return false;
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.l10n.guestCreateFailed(e.toString().split('\n').first),
          ),
        ),
      );
    }
    return false;
  }
}

bool _isAnonymousAuthDisabled(FirebaseAuthException e) {
  return e.code == 'admin-restricted-operation' ||
      e.code == 'operation-not-allowed';
}

void _showAuthRequiredSnack(BuildContext context) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      content: Text(context.l10n.signInOrGuestToParticipate),
    ),
  );
}

Future<void> _syncGuestRankIfNeeded(
  WidgetRef ref,
  AuthService authService,
) async {
  final progress = ref.read(trainingProgressProvider);
  final rankPoints = rankPointsFromLocalProgress(progress);
  final rank = Helpers.calculateRank(rankPoints, AppLocalizations.current);
  await authService.syncGuestRankFromProgress(
    rankPoints: rankPoints,
    rank: rank,
  );
}
