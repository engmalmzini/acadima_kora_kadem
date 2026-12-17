import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../l10n/app_localizations.dart';

class AuthTermsConsentText extends StatelessWidget {
  const AuthTermsConsentText({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final baseStyle = TextStyle(
      color: AppColors.textMuted,
      fontSize: 12,
      height: 1.45,
    );
    final linkStyle = baseStyle.copyWith(
      color: AppColors.accentBright,
      decoration: TextDecoration.underline,
      fontWeight: FontWeight.w600,
    );

    return Text.rich(
      TextSpan(
        style: baseStyle,
        children: [
          TextSpan(text: l10n.authTermsConsentPrefix),
          TextSpan(
            text: l10n.authTermsPrivacyLink,
            style: linkStyle,
            recognizer: TapGestureRecognizer()
              ..onTap = () => context.push('/privacy-policy'),
          ),
          TextSpan(text: l10n.authTermsAnd),
          TextSpan(
            text: l10n.authTermsTermsLink,
            style: linkStyle,
            recognizer: TapGestureRecognizer()
              ..onTap = () => context.push('/terms'),
          ),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}
