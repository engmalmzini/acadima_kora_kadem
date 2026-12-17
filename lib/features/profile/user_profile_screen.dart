import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../core/theme/app_decorations.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/community_provider.dart';
import '../../services/push_notify_service.dart';
import '../community/guest_participation_gate.dart';
import '../shared/widgets/gradient_scaffold.dart';
import '../shared/widgets/guest_badge_widget.dart';
import 'widgets/profile_widgets.dart';

class UserProfileScreen extends ConsumerStatefulWidget {
  final String uid;

  const UserProfileScreen({super.key, required this.uid});

  @override
  ConsumerState<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends ConsumerState<UserProfileScreen> {
  UserModel? _user;
  bool _loadingUser = true;
  bool? _isFollowing;
  bool _isMutual = false;
  bool _followLoading = false;
  int _followersCount = 0;
  int _followingCount = 0;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void didUpdateWidget(covariant UserProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.uid != widget.uid) {
      _loadProfile();
    }
  }

  Future<void> _loadProfile() async {
    setState(() {
      _loadingUser = true;
      _isFollowing = null;
      _isMutual = false;
    });
    final firestore = ref.read(firestoreServiceProvider);
    final user = await firestore.getUser(widget.uid);
    if (!mounted) return;
    setState(() {
      _user = user;
      _followersCount = user?.followersCount ?? 0;
      _followingCount = user?.followingCount ?? 0;
      _loadingUser = false;
    });
    await _loadFollowState();
  }

  Future<void> _loadFollowState() async {
    final me = ref.read(authServiceProvider).currentUser?.uid;
    if (me == null || me == widget.uid) {
      setState(() {
        _isFollowing = false;
        _isMutual = false;
      });
      return;
    }
    final firestore = ref.read(firestoreServiceProvider);
    final following = await firestore.isFollowing(widget.uid, me);
    final mutual =
        following ? await firestore.areMutual(widget.uid, me) : false;
    if (mounted) {
      setState(() {
        _isFollowing = following;
        _isMutual = mutual;
      });
    }
  }

  Future<void> _toggleFollow() async {
    if (widget.uid == ref.read(authServiceProvider).currentUser?.uid) return;

    final ok = await ensureParticipationAccess(context, ref);
    if (!ok || !mounted) return;

    final me = ref.read(authServiceProvider).currentUser?.uid;
    if (me == null || me == widget.uid) return;

    setState(() => _followLoading = true);
    try {
      final firestore = ref.read(firestoreServiceProvider);
      final wasFollowing = _isFollowing == true;
      if (wasFollowing) {
        await firestore.unfollow(widget.uid, me);
      } else {
        await firestore.follow(widget.uid, me);
        final actor = ref.read(currentUserProvider).value;
        final actorName = actor?.displayName.isNotEmpty == true
            ? actor!.displayName
            : (actor?.username ?? '');
        unawaited(
          PushNotifyService(firestore: firestore).notifyUser(
            targetUid: widget.uid,
            actorName: actorName,
            type: PushNotifyType.follow,
            route: '/user/$me',
          ),
        );
      }
      final nowFollowing = !wasFollowing;
      final mutual = nowFollowing
          ? await firestore.areMutual(widget.uid, me)
          : false;
      if (mounted) {
        setState(() {
          _isFollowing = nowFollowing;
          _isMutual = mutual;
          _followersCount = (_followersCount + (nowFollowing ? 1 : -1))
              .clamp(0, 1 << 30);
        });
      }
    } finally {
      if (mounted) setState(() => _followLoading = false);
    }
  }

  void _openCircle({required String tab}) {
    context.push('/user/${widget.uid}/circle?tab=$tab');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final me = ref.watch(authStateProvider).value?.uid;
    final isOwnProfile = me == widget.uid;

    if (_loadingUser) {
      return GradientScaffold(
        appBar: AppBar(title: Text(l10n.myProfile)),
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.accentBright),
        ),
      );
    }

    final user = _user;
    if (user == null) {
      return GradientScaffold(
        appBar: AppBar(title: Text(l10n.myProfile)),
        body: Center(child: Text(l10n.userNotFound)),
      );
    }

    final posts = ref.watch(userPostsProvider(user.uid));

    return GradientScaffold(
      appBar: AppBar(
        title: Text(user.displayName),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              children: [
                ProfileHeroHeader(user: user),
                if (user.isGuest) ...[
                  const SizedBox(height: 8),
                  const GuestBadgeWidget(),
                ],
                const SizedBox(height: 12),
                if (!isOwnProfile)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: JoinCircleButton(
                      isJoined: _isFollowing == true,
                      isMutual: _isMutual,
                      loading:
                          _followLoading || (me != null && _isFollowing == null),
                      onPressed: _toggleFollow,
                    ),
                  ),
                if (user.isGuest && isOwnProfile)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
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
                const SizedBox(height: 12),
                TrainingCircleStats(
                  followersCount: _followersCount,
                  followingCount: _followingCount,
                  onFollowersTap: () => _openCircle(tab: 'followers'),
                  onFollowingTap: () => _openCircle(tab: 'following'),
                ),
                if (user.hasSkillRatings) ...[
                  const SizedBox(height: 12),
                  PlayerSkillRatingsCard(user: user),
                ],
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      posts.when(
                        data: (p) => ProfileStatCard(
                          icon: Icons.forum_rounded,
                          value: '${p.length}',
                          label: l10n.postsLabel,
                          color: AppColors.accentBright,
                        ),
                        loading: () => ProfileStatCard(
                          icon: Icons.forum_rounded,
                          value: '...',
                          label: l10n.postsLabel,
                          color: AppColors.accentBright,
                        ),
                        error: (_, __) => ProfileStatCard(
                          icon: Icons.forum_rounded,
                          value: '0',
                          label: l10n.postsLabel,
                          color: AppColors.accentBright,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
          posts.when(
            data: (list) {
              if (list.isEmpty) {
                return SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(l10n.noPostsYet),
                    ),
                  ),
                );
              }
              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, i) {
                    final p = list[i];
                    return ListTile(
                      title: Text(
                        p.content,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(l10n.likesAndComments(p.likesCount, 0)),
                      onTap: () => context.push('/post/${p.id}'),
                    );
                  },
                  childCount: list.length,
                ),
              );
            },
            loading: () => const SliverToBoxAdapter(
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => SliverToBoxAdapter(
              child: Center(child: Text(l10n.genericError('$e'))),
            ),
          ),
        ],
      ),
    );
  }
}
