import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_info.dart';
import '../../core/theme/app_decorations.dart';
import '../../l10n/app_localizations.dart';
import 'widgets/info_widgets.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  Future<void> _openUrl(BuildContext context, String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.linkOpenFailed)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return InfoPageScaffold(
      title: l10n.aboutTitle,
      children: [
        InfoHeroCard(
          icon: Icons.sports_soccer_rounded,
          title: l10n.appName,
          subtitle: l10n.aboutIntro,
        ),
        const SizedBox(height: 18),
        InfoSectionCard(
          title: l10n.aboutVisionTitle,
          body: l10n.aboutVisionBody,
        ),
        const SizedBox(height: 12),
        InfoSectionCard(
          title: l10n.aboutFeaturesTitle,
          body: l10n.aboutFeaturesBody,
          bullets: [
            l10n.aboutBullet1,
            l10n.aboutBullet2,
            l10n.aboutBullet3,
            l10n.aboutBullet4,
            l10n.aboutBullet5,
          ],
        ),
        const SizedBox(height: 12),
        InfoFeatureGrid(
          items: [
            InfoFeatureItem(
              icon: Icons.fitness_center_rounded,
              title: l10n.aboutFeature1Title,
              subtitle: l10n.aboutFeature1Sub,
              color: AppColors.accentBright,
            ),
            InfoFeatureItem(
              icon: Icons.emoji_events_rounded,
              title: l10n.aboutFeature2Title,
              subtitle: l10n.aboutFeature2Sub,
              color: AppColors.rankGold,
            ),
            InfoFeatureItem(
              icon: Icons.groups_rounded,
              title: l10n.aboutFeature3Title,
              subtitle: l10n.aboutFeature3Sub,
              color: AppColors.primaryLight,
            ),
            InfoFeatureItem(
              icon: Icons.verified_user_rounded,
              title: l10n.aboutFeature4Title,
              subtitle: l10n.aboutFeature4Sub,
              color: AppColors.success,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: AppDecorations.glassCard(radius: 18),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: AppDecorations.accentGradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.code_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.developerLabel,
                      style: const TextStyle(
                        color: AppColors.accentBright,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.developerName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.developerRole,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        InfoContactCard(
          title: l10n.aboutAdsContactTitle,
          subtitle: l10n.aboutAdsContactBody,
          actions: [
            InfoContactAction(
              icon: Icons.chat_rounded,
              label: l10n.contactWhatsApp,
              value: AppInfo.contactPhoneDisplay,
              color: const Color(0xFF25D366),
              onTap: () => _openUrl(context, AppInfo.whatsAppUrl),
            ),
            InfoContactAction(
              icon: Icons.send_rounded,
              label: l10n.contactTelegram,
              value: AppInfo.contactPhoneDisplay,
              color: const Color(0xFF229ED9),
              onTap: () => _openUrl(context, AppInfo.telegramUrl),
            ),
            InfoContactAction(
              icon: Icons.email_rounded,
              label: l10n.contactEmail,
              value: AppInfo.contactEmail,
              color: AppColors.accentBright,
              onTap: () {
                final subject = Uri.encodeComponent(
                  l10n.contactEmailSubject(l10n.appName),
                );
                _openUrl(
                  context,
                  'mailto:${AppInfo.contactEmail}?subject=$subject',
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 16),
        Center(
          child: Text(
            l10n.appVersionFooter(l10n.appName, l10n.version),
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}
