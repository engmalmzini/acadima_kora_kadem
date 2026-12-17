import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/training_data.dart';
import '../../l10n/app_localizations.dart';
import '../../core/theme/app_decorations.dart';
import '../../providers/auth_provider.dart';
import '../../providers/community_provider.dart';
import '../../core/utils/training_progress_utils.dart';
import '../../providers/training_progress_provider.dart';
import '../../providers/training_provider.dart';
import '../shared/widgets/gradient_scaffold.dart';
import 'widgets/profile_widgets.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStateProvider);
    final user = ref.watch(currentUserProvider);
    final completedDays = ref.watch(completedDaysProvider);
    final position = ref.watch(positionProvider);
    final level = ref.watch(trainingLevelProvider);
    final progressMap = ref.watch(trainingProgressProvider);

    final l10n = context.l10n;
    return GradientScaffold(
      nested: true,
      appBar: AppBar(
        title: Text(l10n.myProfile),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_rounded),
            tooltip: l10n.settingsTooltip,
            onPressed: () => context.go('/settings'),
          ),
        ],
      ),
      body: auth.when(
        data: (firebaseUser) {
          if (firebaseUser == null) {
            return ProfileGuestView(
              onLogin: () => context.push('/login'),
              onRegister: () => context.push('/register'),
            );
          }

          return user.when(
            data: (u) {
              if (u == null) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const CircularProgressIndicator(
                        color: AppColors.accentBright,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.loadingProfile,
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                );
              }

              final completed = completedDays.length;
              final progress = calculatePlanProgress(progressMap, position, level);
              final posts = ref.watch(myPostsProvider);

              return CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Column(
                      children: [
                        ProfileHeroHeader(user: u),
                        if (u.isGuest) ...[
                          const SizedBox(height: 8),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: AppDecorations.glassCard(radius: 12),
                              child: Column(
                                children: [
                                  Text(
                                    l10n.guestAccountNote,
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,
                                      height: 1.45,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 10),
                                  SizedBox(
                                    width: double.infinity,
                                    child: OutlinedButton.icon(
                                      onPressed: () =>
                                          context.push('/set-password'),
                                      icon: const Icon(
                                        Icons.lock_open_rounded,
                                        size: 18,
                                      ),
                                      label: Text(l10n.setPasswordCta),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        TrainingCircleStats(
                          followersCount: u.followersCount,
                          followingCount: u.followingCount,
                          onFollowersTap: () =>
                              context.push('/user/${u.uid}/circle?tab=followers'),
                          onFollowingTap: () =>
                              context.push('/user/${u.uid}/circle?tab=following'),
                        ),
                        const SizedBox(height: 16),
                        RankProgressCard(
                          rankPoints: u.rankPoints,
                          rank: u.rank,
                        ),
                        if (u.hasSkillRatings) ...[
                          const SizedBox(height: 12),
                          PlayerSkillRatingsCard(user: u),
                        ],
                        const SizedBox(height: 12),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () =>
                                      context.push('/rating-test'),
                                  icon: const Icon(Icons.quiz_outlined),
                                  label: Text(l10n.ratingTestTitle),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () =>
                                      context.push('/rating-card'),
                                  icon: const Icon(Icons.badge_outlined),
                                  label: Text(l10n.ratingCardTitle),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Row(
                            children: [
                              ProfileStatCard(
                                icon: Icons.calendar_month_rounded,
                                value: '$completed',
                                label: l10n.trainingDaysLabel,
                                color: AppColors.accentBright,
                              ),
                              const SizedBox(width: 10),
                              posts.when(
                                data: (p) => ProfileStatCard(
                                  icon: Icons.forum_rounded,
                                  value: '${p.length}',
                                  label: l10n.postsLabel,
                                  color: AppColors.primaryLight,
                                ),
                                loading: () => ProfileStatCard(
                                  icon: Icons.forum_rounded,
                                  value: '...',
                                  label: l10n.postsLabel,
                                  color: AppColors.primaryLight,
                                ),
                                error: (_, __) => ProfileStatCard(
                                  icon: Icons.forum_rounded,
                                  value: '0',
                                  label: l10n.postsLabel,
                                  color: AppColors.primaryLight,
                                ),
                              ),
                              const SizedBox(width: 10),
                              ProfileStatCard(
                                icon: Icons.star_rounded,
                                value: '${u.rankPoints}',
                                label: l10n.pointsLabel,
                                color: AppColors.rankGold,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: AppDecorations.glassCard(radius: 14),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 48,
                                  height: 48,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      CircularProgressIndicator(
                                        value: progress,
                                        strokeWidth: 5,
                                        backgroundColor: AppColors.cardElevated,
                                        color: AppColors.success,
                                      ),
                                      Text(
                                        '${(progress * 100).round()}%',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.success,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n.planProgress,
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13,
                                        ),
                                      ),
                                      Text(
                                        l10n.exercisesCompleted(
                                          completed,
                                          TrainingData.totalDays,
                                        ),
                                        style: TextStyle(
                                          color: AppColors.textSecondary,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                TextButton(
                                  onPressed: () => context.go('/home'),
                                  child: Text(l10n.continueTraining),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  onPressed: () =>
                                      context.push('/edit-profile'),
                                  icon: const Icon(Icons.edit_rounded, size: 20),
                                  label: Text(
                                    l10n.editProfile,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  onPressed: () => context.go('/community'),
                                  icon: const Icon(
                                    Icons.people_rounded,
                                    size: 20,
                                  ),
                                  label: Text(
                                    l10n.communityNav,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color:
                                      AppColors.primary.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.article_rounded,
                                  color: AppColors.accent,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                l10n.myPosts,
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                  posts.when(
                    data: (postList) {
                      if (postList.isEmpty) {
                        return SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Container(
                              padding: const EdgeInsets.all(28),
                              decoration: AppDecorations.glassCard(radius: 16),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.edit_note_rounded,
                                    size: 48,
                                    color: AppColors.textMuted,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    l10n.noPostsYet,
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    l10n.shareInCommunityPrompt,
                                    style: TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  OutlinedButton.icon(
                                    onPressed: () =>
                                        context.push('/create-post'),
                                    icon: const Icon(Icons.add_rounded),
                                    label: Text(l10n.createPost),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }
                      return SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                        sliver: SliverList.separated(
                          itemCount: postList.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final p = postList[index];
                            return Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () => context.push('/post/${p.id}'),
                                borderRadius: BorderRadius.circular(16),
                                child: Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: AppDecorations.glassCard(
                                    radius: 16,
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 40,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          gradient:
                                              AppDecorations.accentGradient,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: const Icon(
                                          Icons.chat_bubble_rounded,
                                          color: AppColors.navyDeep,
                                          size: 18,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              p.content,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 13,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              l10n.likesAndComments(
                                                p.likesCount,
                                                p.commentsCount,
                                              ),
                                              style: TextStyle(
                                                color: AppColors.textMuted,
                                                fontSize: 11,
                                              ),
                                            ),
                                            if (!p.isPublished) ...[
                                              const SizedBox(height: 6),
                                              Text(
                                                l10n.ratingPostPrivate,
                                                style: const TextStyle(
                                                  color: AppColors.rankGold,
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                      const Icon(
                                        Icons.chevron_left_rounded,
                                        color: AppColors.accent,
                                      ),
                                      if (!p.isPublished)
                                        TextButton(
                                          onPressed: () async {
                                            await ref
                                                .read(firestoreServiceProvider)
                                                .publishPost(p.id);
                                            ref.invalidate(myPostsProvider);
                                          },
                                          child: Text(l10n.ratingMakePublic),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                    loading: () => const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.accentBright,
                          ),
                        ),
                      ),
                    ),
                    error: (e, _) => SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: AppDecorations.glassCard(radius: 16),
                          child: Column(
                            children: [
                              Icon(
                                Icons.cloud_off_rounded,
                                size: 40,
                                color: AppColors.textMuted,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                l10n.failedLoadYourPosts,
                                style: TextStyle(fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _myPostsErrorMessage(e, l10n),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 13,
                                  height: 1.45,
                                ),
                              ),
                              const SizedBox(height: 16),
                              TextButton.icon(
                                onPressed: () =>
                                    ref.invalidate(myPostsProvider),
                                icon: const Icon(Icons.refresh_rounded),
                                label: Text(l10n.retry),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
            loading: () => const Center(
              child: CircularProgressIndicator(color: AppColors.accentBright),
            ),
            error: (e, _) => Center(child: Text(l10n.genericError('$e'))),
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.accentBright),
        ),
        error: (e, _) => Center(child: Text(l10n.genericError('$e'))),
      ),
    );
  }
}

String _myPostsErrorMessage(Object error, AppLocalizations l10n) {
  final message = error.toString();
  if (message.contains('permission-denied') ||
      message.contains('PERMISSION_DENIED')) {
    return l10n.firestorePermissionError;
  }
  if (message.contains('index') || message.contains('FAILED_PRECONDITION')) {
    return l10n.firestoreIndexError(l10n.firestoreIndexLinkHint);
  }
  return l10n.checkInternetError;
}
