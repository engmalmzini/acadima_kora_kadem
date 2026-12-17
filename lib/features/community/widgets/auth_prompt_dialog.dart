import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../guest_participation_gate.dart';

/// بوابة المشاركة — حوار المقدمة يظهر مرة واحدة فقط.
class AuthPromptDialog {
  static Future<bool> ensure(
    BuildContext context,
    WidgetRef ref, {
    VoidCallback? onGranted,
    VoidCallback? onLogin,
  }) async {
    final ok = await ensureParticipationAccess(context, ref);
    if (ok) {
      onGranted?.call();
    }
    return ok;
  }

  @Deprecated('Use AuthPromptDialog.ensure')
  static void show(
    BuildContext context,
    WidgetRef ref, {
    required VoidCallback onGuestContinue,
    required VoidCallback onAuth,
  }) {
    ensure(context, ref, onGranted: onGuestContinue).then((ok) {
      if (!ok && context.mounted) {
        // إن اختار تسجيل الدخول من الحوار
      }
    });
  }
}
