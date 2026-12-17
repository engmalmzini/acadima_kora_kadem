import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/position_keys.dart';
import '../../core/constants/training_data.dart';
import '../../core/theme/app_decorations.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/auth_provider.dart';
import '../../core/constants/training_levels.dart';
import '../../providers/locale_provider.dart';
import '../../providers/training_progress_provider.dart';
import '../../providers/training_provider.dart';
import '../shared/widgets/gradient_scaffold.dart';
import '../shared/widgets/position_icon.dart';
import 'widgets/guest_posts_link_settings_tile.dart';
import 'widgets/settings_tile.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final position = ref.watch(positionProvider);
    final level = ref.watch(trainingLevelProvider);
    final locale = ref.watch(localeProvider);
    final auth = ref.watch(authStateProvider);
    final user = ref.watch(currentUserProvider);
    final isLoggedIn = auth.value != null;
    final isAdmin = ref.watch(isAdminProvider);

    Future<void> showLanguagePicker() async {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppColors.cardBackground,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (sheetContext) {
          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.55,
            minChildSize: 0.35,
            maxChildSize: 0.92,
            builder: (context, scrollController) {
              return ListView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.textMuted.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.languageTitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final code in LocaleNotifier.supportedCodes)
                    ListTile(
                      leading: Icon(
                        locale.languageCode == code
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_off_rounded,
                        color: locale.languageCode == code
                            ? AppColors.accentBright
                            : AppColors.textMuted,
                      ),
                      title: Text(l10n.languageLabelForCode(code)),
                      onTap: () async {
                        await ref
                            .read(localeProvider.notifier)
                            .setLocale(Locale(code));
                        if (sheetContext.mounted) {
                          Navigator.pop(sheetContext);
                        }
                      },
                    ),
                ],
              );
            },
          );
        },
      );
    }

    return GradientScaffold(
      nested: true,
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.settingsYourSettings,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.settingsCustomize,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isLoggedIn)
            SliverToBoxAdapter(
              child: user.when(
                data: (u) {
                  if (u == null) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                    child: _AccountSummaryCard(
                      displayName: u.displayName,
                      username: u.username,
                      position: l10n.displayPosition(u.position),
                      rank: l10n.displayRank(u.rank, points: u.rankPoints),
                      photoUrl: u.photoUrl,
                      positionKey: PositionKeys.normalize(u.position),
                      onTap: () => context.go('/profile'),
                    ),
                  );
                },
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
              ),
            ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            sliver: SliverToBoxAdapter(
              child: SettingsSection(
                title: l10n.settingsTrainingSection,
                subtitle: l10n.settingsTrainingSectionSub,
                children: [
                  SettingsTile(
                    icon: Icons.leaderboard_rounded,
                    title: l10n.settingsPlanLevel,
                    subtitle: TrainingLevels.labelFor(level, l10n),
                    iconColor: AppColors.accentBright,
                    onTap: () => context.push('/onboarding/level?from=settings'),
                  ),
                  SettingsTile(
                    icon: Icons.sports_soccer_rounded,
                    title: l10n.settingsCurrentPosition,
                    subtitle: l10n.displayPosition(position),
                    iconColor: AppColors.accent,
                  ),
                  SettingsTile(
                    icon: Icons.psychology_alt_rounded,
                    title: l10n.settingsPositionQuiz,
                    subtitle: l10n.settingsPositionQuizSub,
                    iconColor: AppColors.accentBright,
                    onTap: () => context.push('/position-quiz?from=settings'),
                  ),
                  SettingsTile(
                    icon: Icons.swap_horiz_rounded,
                    title: l10n.settingsChangePosition,
                    subtitle: l10n.settingsChangePositionSub,
                    iconColor: AppColors.primaryLight,
                    onTap: () => context.push('/onboarding?from=settings'),
                  ),
                  SettingsTile(
                    icon: Icons.restart_alt_rounded,
                    title: l10n.settingsResetProgress,
                    subtitle: l10n.settingsResetProgressSub,
                    iconColor: AppColors.errorRed,
                    onTap: () async {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: Text(l10n.resetProgressTitle),
                          content: Text(
                            l10n.resetProgressMessage(
                              l10n.displayPosition(position),
                              TrainingLevels.labelFor(level, l10n),
                            ),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: Text(l10n.cancel),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.errorRed,
                              ),
                              child: Text(l10n.resetProgressConfirm),
                            ),
                          ],
                        ),
                      );
                      if (confirmed != true || !context.mounted) return;
                      await ref
                          .read(trainingProgressControllerProvider)
                          .resetCurrentPlanProgress();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.resetProgressSuccess)),
                        );
                      }
                    },
                  ),
                  SettingsTile(
                    icon: Icons.fitness_center_rounded,
                    title: l10n.settingsTrainingPlan,
                    subtitle: l10n.trainingPlanDaysSubtitle(TrainingData.totalDays),
                    iconColor: AppColors.success,
                    onTap: () => context.go('/home'),
                    showDivider: false,
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            sliver: SliverToBoxAdapter(
              child: SettingsSection(
                title: l10n.languageTitle,
                children: [
                  SettingsTile(
                    icon: Icons.language_rounded,
                    title: l10n.languageTitle,
                    subtitle: l10n.languageLabelForCode(locale.languageCode),
                    iconColor: AppColors.accent,
                    onTap: showLanguagePicker,
                    showDivider: false,
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            sliver: SliverToBoxAdapter(
              child: SettingsSection(
                title: l10n.settingsAboutSection,
                children: [
                  SettingsTile(
                    icon: Icons.info_outline_rounded,
                    title: l10n.settingsAboutUs,
                    subtitle: l10n.settingsAboutUsSub,
                    iconColor: AppColors.accent,
                    onTap: () => context.push('/about'),
                  ),
                  SettingsTile(
                    icon: Icons.privacy_tip_outlined,
                    title: l10n.settingsPrivacy,
                    subtitle: l10n.settingsPrivacySub,
                    iconColor: AppColors.primaryLight,
                    onTap: () => context.push('/privacy-policy'),
                  ),
                  SettingsTile(
                    icon: Icons.gavel_rounded,
                    title: l10n.settingsTerms,
                    subtitle: l10n.settingsTermsSub,
                    iconColor: AppColors.accent,
                    onTap: () => context.push('/terms'),
                  ),
                  SettingsTile(
                    icon: Icons.sports_rounded,
                    title: l10n.settingsPositionsAvailable,
                    subtitle: l10n.settingsPositionsAvailableSub,
                    iconColor: AppColors.primaryLight,
                  ),
                  SettingsTile(
                    icon: Icons.emoji_events_rounded,
                    title: l10n.settingsRankSystem,
                    subtitle: l10n.settingsRankSystemSub,
                    iconColor: AppColors.rankGold,
                    showDivider: false,
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            sliver: SliverToBoxAdapter(
              child: SettingsSection(
                title: l10n.settingsAccountSection,
                children: [
                  if (!isLoggedIn)
                    SettingsTile(
                      icon: Icons.login_rounded,
                      title: l10n.settingsLogin,
                      subtitle: l10n.settingsLoginSub,
                      iconColor: AppColors.accentBright,
                      onTap: () => context.push('/login'),
                    ),
                  if (!isLoggedIn)
                    SettingsTile(
                      icon: Icons.person_add_rounded,
                      title: l10n.settingsRegister,
                      subtitle: l10n.settingsRegisterSub,
                      iconColor: AppColors.primaryLight,
                      onTap: () => context.push('/register'),
                    ),
                  if (isLoggedIn)
                    SettingsTile(
                      icon: Icons.person_rounded,
                      title: l10n.settingsMyProfile,
                      subtitle: l10n.settingsMyProfileSub,
                      iconColor: AppColors.accent,
                      onTap: () => context.go('/profile'),
                    ),
                  if (isLoggedIn)
                    SettingsTile(
                      icon: Icons.edit_rounded,
                      title: l10n.settingsEditProfile,
                      onTap: () => context.push('/edit-profile'),
                    ),
                  if (isLoggedIn)
                    user.maybeWhen(
                      data: (u) {
                        if (u == null || !u.isGuest) {
                          return const SizedBox.shrink();
                        }
                        return SettingsTile(
                          icon: Icons.lock_open_rounded,
                          title: l10n.setPasswordTitle,
                          subtitle: l10n.setPasswordSubtitle,
                          iconColor: AppColors.accentBright,
                          onTap: () => context.push('/set-password'),
                        );
                      },
                      orElse: () => const SizedBox.shrink(),
                    ),
                  if (isLoggedIn) const GuestPostsLinkSettingsTile(),
                  if (isLoggedIn && isAdmin)
                    SettingsTile(
                      icon: Icons.admin_panel_settings_outlined,
                      title: l10n.settingsAdminPanel,
                      subtitle: l10n.settingsAdminPanelSub,
                      iconColor: AppColors.accentBright,
                      onTap: () => context.push('/admin'),
                    ),
                  SettingsTile(
                    icon: Icons.delete_forever_rounded,
                    title: l10n.settingsDeleteAccount,
                    subtitle: l10n.settingsDeleteAccountSub,
                    iconColor: AppColors.errorRed,
                    iconBgColor: AppColors.errorRed.withValues(alpha: 0.12),
                    onTap: () async {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: Text(l10n.deleteAccountTitle),
                          content: Text(l10n.deleteAccountMessage),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: Text(l10n.cancel),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.errorRed,
                              ),
                              child: Text(l10n.deleteAccountConfirm),
                            ),
                          ],
                        ),
                      );
                      if (confirmed != true || !context.mounted) return;
                      try {
                        await performAccountDeletion(ref);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(l10n.deleteAccountSuccess),
                            ),
                          );
                          context.go('/splash');
                        }
                      } on FirebaseAuthException catch (e) {
                        if (!context.mounted) return;
                        final message = e.code == 'requires-recent-login'
                            ? l10n.deleteAccountRequiresReauth
                            : (e.message ?? l10n.genericError(e.code));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(message)),
                        );
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(l10n.genericError('$e')),
                            ),
                          );
                        }
                      }
                    },
                  ),
                  SettingsTile(
                    icon: Icons.logout_rounded,
                    title: isLoggedIn
                        ? l10n.settingsLogout
                        : l10n.settingsBackToTraining,
                    subtitle: isLoggedIn
                        ? l10n.settingsLogoutSub
                        : l10n.settingsContinueGuestSub,
                    iconColor: isLoggedIn ? AppColors.errorRed : AppColors.accent,
                    iconBgColor: isLoggedIn
                        ? AppColors.errorRed.withValues(alpha: 0.12)
                        : AppColors.primary.withValues(alpha: 0.2),
                    onTap: () async {
                      if (isLoggedIn) {
                        await performAppLogout(ref);
                      }
                      if (context.mounted) context.go('/home');
                    },
                    showDivider: false,
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              child: Center(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        gradient: AppDecorations.heroGradient,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.sports_soccer_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      l10n.appName,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.version,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountSummaryCard extends StatelessWidget {
  final String displayName;
  final String username;
  final String position;
  final String rank;
  final String positionKey;
  final String? photoUrl;
  final VoidCallback onTap;

  const _AccountSummaryCard({
    required this.displayName,
    required this.username,
    required this.position,
    required this.rank,
    required this.positionKey,
    required this.photoUrl,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: AppDecorations.heroGradient,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.35),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: Colors.white.withValues(alpha: 0.2),
                backgroundImage:
                    photoUrl != null ? NetworkImage(photoUrl!) : null,
                child: photoUrl == null
                    ? PositionIcon(
                        positionKey: positionKey,
                        size: 36,
                        plain: true,
                      )
                    : null,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      '@$username',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _miniBadge(position),
                        const SizedBox(width: 6),
                        _miniBadge(rank, gold: true),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_left_rounded,
                color: Colors.white.withValues(alpha: 0.8),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _miniBadge(String text, {bool gold = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: gold ? 0.25 : 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: gold ? AppColors.rankGold : Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
