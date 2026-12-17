import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_info.dart';
import '../../l10n/app_localizations.dart';
import 'widgets/info_widgets.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  Future<void> _openEmail(BuildContext context) async {
    final l10n = context.l10n;
    final subject = Uri.encodeComponent(l10n.contactEmailSubject(l10n.appName));
    final uri = Uri.parse('mailto:${AppInfo.contactEmail}?subject=$subject');
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (context.mounted) {
        await copyInfoText(context, AppInfo.contactEmail);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return InfoPageScaffold(
      title: l10n.privacyTitle,
      children: [
        InfoHeroCard(
          icon: Icons.privacy_tip_rounded,
          title: l10n.privacyIntroTitle,
          subtitle: l10n.privacyIntroBody(l10n.appName),
        ),
        const SizedBox(height: 14),
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            l10n.privacyLastUpdated(l10n.privacyUpdatedDate),
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(height: 12),
        InfoSectionCard(
          title: l10n.privacyS1Title,
          body: l10n.privacyS1Body,
        ),
        const SizedBox(height: 12),
        InfoSectionCard(
          title: l10n.privacyS2Title,
          body: l10n.privacyS2Body,
          bullets: [
            l10n.privacyS2B1,
            l10n.privacyS2B2,
            l10n.privacyS2B3,
            l10n.privacyS2B4,
            l10n.privacyS2B5,
            l10n.privacyS2B6,
          ],
        ),
        const SizedBox(height: 12),
        InfoSectionCard(
          title: l10n.privacyS3Title,
          body: l10n.privacyS3Body,
          bullets: [
            l10n.privacyS3B1,
            l10n.privacyS3B2,
            l10n.privacyS3B3,
            l10n.privacyS3B4,
            l10n.privacyS3B5,
          ],
        ),
        const SizedBox(height: 12),
        InfoSectionCard(
          title: l10n.privacyS4Title,
          body: l10n.privacyS4Body,
        ),
        const SizedBox(height: 12),
        InfoSectionCard(
          title: l10n.privacyS5Title,
          body: l10n.privacyS5Body,
        ),
        const SizedBox(height: 12),
        InfoSectionCard(
          title: l10n.privacyS6Title,
          body: l10n.privacyS6Body,
        ),
        const SizedBox(height: 12),
        InfoSectionCard(
          title: l10n.privacyS7Title,
          body: l10n.privacyS7Body,
          bullets: [
            l10n.privacyS7B1,
            l10n.privacyS7B2,
            l10n.privacyS7B3,
            l10n.privacyS7B4,
          ],
        ),
        const SizedBox(height: 12),
        InfoSectionCard(
          title: l10n.privacyS8Title,
          body: l10n.privacyS8Body,
        ),
        const SizedBox(height: 12),
        InfoSectionCard(
          title: l10n.privacyS9Title,
          body: l10n.privacyS9Body,
        ),
        const SizedBox(height: 12),
        InfoSectionCard(
          title: l10n.privacyS10Title,
          body: l10n.privacyS10Body,
        ),
        const SizedBox(height: 12),
        InfoContactCard(
          title: l10n.privacyS11Title,
          subtitle: l10n.privacyS11Body(l10n.developerName),
          actions: [
            InfoContactAction(
              icon: Icons.email_rounded,
              label: l10n.contactEmail,
              value: AppInfo.contactEmail,
              color: AppColors.accentBright,
              onTap: () => _openEmail(context),
            ),
            InfoContactAction(
              icon: Icons.chat_rounded,
              label: l10n.contactWhatsApp,
              value: AppInfo.contactPhoneDisplay,
              color: const Color(0xFF25D366),
              onTap: () async {
                final uri = Uri.parse(AppInfo.whatsAppUrl);
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              },
            ),
          ],
        ),
      ],
    );
  }
}
