import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/auth_provider.dart';
import '../../providers/training_provider.dart';
import 'guest_posts_claim_flow.dart';

Future<void> runGoogleSignInFlow({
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
    final result = await ref.read(authServiceProvider).signInWithGoogle();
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
        debugPrint('Post-Google onboarding setup failed: $e\n$st');
      }
    }

    if (context.mounted) {
      await runGuestPostsClaimFlowIfNeeded(
        ref: ref,
        context: context,
        navigateHome: false,
      );
    }
  } on FirebaseAuthException catch (e, st) {
    caughtError = e;
    debugPrint('FirebaseAuthException in Google flow: ${e.code} ${e.message}\n$st');
  } catch (e, st) {
    caughtError = e;
    debugPrint('Google sign-in flow error: $e\n$st');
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

  final errorMessage = _googleSignInErrorMessage(caughtError, l10n);
  if (errorMessage == null) return;
  setError(errorMessage);
}

String? _googleSignInErrorMessage(Object error, AppLocalizations l10n) {
  if (error is PlatformException) {
    if (error.code == 'sign_in_canceled') return null;
    if (_isGoogleDeveloperError(error)) {
      return l10n.googleSignInDeveloperError;
    }
  }

  final message = error.toString();
  if (message.contains('sign_in_canceled') ||
      message.contains('SignInCanceledException')) {
    return null;
  }
  if (_isGoogleDeveloperError(error)) {
    return l10n.googleSignInDeveloperError;
  }

  if (error is FirebaseAuthException) {
    return error.message ?? l10n.googleSignInFailed;
  }
  return l10n.googleSignInFailed;
}

bool _isGoogleDeveloperError(Object error) {
  final text = error.toString().toLowerCase();
  if (error is PlatformException) {
    final msg = (error.message ?? '').toLowerCase();
    if (msg.contains('10') || msg.contains('developer_error')) return true;
  }
  return text.contains('apiexception: 10') ||
      text.contains('developer_error') ||
      text.contains('12500');
}
