import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../l10n/app_localizations.dart';
import 'widgets/info_widgets.dart';

class TermsAndConditionsScreen extends StatelessWidget {
  const TermsAndConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return InfoPageScaffold(
      title: l10n.termsTitle,
      children: [
        InfoHeroCard(
          icon: Icons.gavel_rounded,
          title: l10n.termsIntroTitle,
          subtitle: l10n.termsIntroBody(l10n.appName),
        ),
        const SizedBox(height: 14),
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            l10n.termsLastUpdated(l10n.privacyUpdatedDate),
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(height: 12),
        InfoSectionCard(
          title: l10n.termsS1Title,
          body: l10n.termsS1Body,
        ),
        const SizedBox(height: 12),
        InfoSectionCard(
          title: l10n.termsS2Title,
          body: l10n.termsS2Body,
          bullets: [
            l10n.termsS2B1,
            l10n.termsS2B2,
            l10n.termsS2B3,
            l10n.termsS2B4,
          ],
        ),
        const SizedBox(height: 12),
        InfoSectionCard(
          title: l10n.termsS3Title,
          body: l10n.termsS3Body,
        ),
        const SizedBox(height: 12),
        InfoSectionCard(
          title: l10n.termsS4Title,
          body: l10n.termsS4Body,
        ),
        const SizedBox(height: 12),
        InfoSectionCard(
          title: l10n.termsS5Title,
          body: l10n.termsS5Body,
        ),
      ],
    );
  }
}
