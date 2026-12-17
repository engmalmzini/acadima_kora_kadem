import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/auth_provider.dart';
import '../../providers/training_provider.dart';
import 'guest_posts_claim_flow.dart';

Future<void> runAppleSignInFlow({
  required WidgetRef ref,
  required BuildContext context,
  required ValueSetter<bool> setLoading,
  required ValueSetter<String?> setError,
}) async {
  final l10n = context.l10n;
  setLoading(true);
  setError(null);

  Object? caughtError;

  try {
    final result = await ref.read(authServiceProvider).signInWithApple();
    if (result == null) {
      setLoading(false);
      return;
    }

    if (result.profile.isSuspended) {
      await ref.read(authServiceProvider).logout();
      setError(l10n.accountSuspended);
      setLoading(false);
      return;
    }

    if (result.isNewUser) {
      try {
        await ref
            .read(positionProvider.notifier)
            .setPosition(result.profile.position);
        await ref.read(onboardingCompleteProvider.notifier).complete();
      } catch (e, st) {
        debugPrint('Post-Apple onboarding setup failed: $e\n$st');
      }
    }

    if (context.mounted) {
      await runGuestPostsClaimFlowIfNeeded(
        ref: ref,
        context: context,
        navigateHome: false,
      );
    }
  } on SignInWithAppleAuthorizationException catch (e, st) {
    caughtError = e;
    debugPrint('Apple authorization error: ${e.code} ${e.message}\n$st');
  } on FirebaseAuthException catch (e, st) {
    caughtError = e;
    debugPrint('FirebaseAuthException in Apple flow: ${e.code} ${e.message}\n$st');
  } catch (e, st) {
    caughtError = e;
    debugPrint('Apple sign-in flow error: $e\n$st');
  } finally {
    setLoading(false);
  }

  final authService = ref.read(authServiceProvider);
  if (authService.isSignedIn) {
    ref.invalidate(authStateProvider);
    ref.invalidate(currentUserProvider);
    if (context.mounted) {
      final returnTo =
          GoRouterState.of(context).uri.queryParameters['return'];
      if (returnTo != null &&
          returnTo.startsWith('/') &&
          !returnTo.startsWith('//')) {
        context.go(returnTo);
      } else {
        context.go('/home');
      }
    }
    return;
  }

  if (caughtError == null) return;
  final errorMessage = _appleSignInErrorMessage(caughtError, l10n);
  if (errorMessage == null) return;
  setError(errorMessage);
}

String? _appleSignInErrorMessage(Object error, AppLocalizations l10n) {
  if (error is SignInWithAppleAuthorizationException) {
    if (error.code == AuthorizationErrorCode.canceled) return null;
    return l10n.appleSignInFailed;
  }
  final message = error.toString().toLowerCase();
  if (message.contains('canceled') || message.contains('cancelled')) {
    return null;
  }
  if (error is FirebaseAuthException) {
    return error.message ?? l10n.appleSignInFailed;
  }
  return l10n.appleSignInFailed;
}
