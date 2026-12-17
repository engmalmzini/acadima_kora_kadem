import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/push_notify_service.dart';
import '../community/guest_participation_gate.dart';
import '../shared/widgets/gradient_scaffold.dart';
import 'widgets/profile_widgets.dart';

class TrainingCircleScreen extends ConsumerStatefulWidget {
  final String uid;
  final String initialTab;

  const TrainingCircleScreen({
    super.key,
    required this.uid,
    this.initialTab = 'followers',
  });

  @override
  ConsumerState<TrainingCircleScreen> createState() =>
      _TrainingCircleScreenState();
}

class _TrainingCircleScreenState extends ConsumerState<TrainingCircleScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  List<UserModel>? _followers;
  List<UserModel>? _following;
  bool _loadingFollowers = true;
  bool _loadingFollowing = true;
  final Set<String> _joinedIds = {};
  final Set<String> _actionLoading = {};

  @override
  void initState() {
    super.initState();
    final initial =
        widget.initialTab == 'following' ? 1 : 0;
    _tabs = TabController(length: 2, vsync: this, initialIndex: initial);
    _loadLists();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _loadLists() async {
    final firestore = ref.read(firestoreServiceProvider);
    final me = ref.read(authServiceProvider).currentUser?.uid;

    final followersFuture = firestore.listFollowers(widget.uid);
    final followingFuture = firestore.listFollowing(widget.uid);

    final results = await Future.wait([followersFuture, followingFuture]);
    if (!mounted) return;

    final followers = results[0];
    final following = results[1];

    final joined = <String>{};
    if (me != null) {
      final checks = await Future.wait([
        ...followers
            .where((u) => u.uid != me)
            .map((u) => firestore.isFollowing(u.uid, me)),
        ...following
            .where((u) => u.uid != me)
            .map((u) => firestore.isFollowing(u.uid, me)),
      ]);
      var i = 0;
      for (final u in followers.where((u) => u.uid != me)) {
        if (checks[i++]) joined.add(u.uid);
      }
      for (final u in following.where((u) => u.uid != me)) {
        if (checks[i++]) joined.add(u.uid);
      }
    }

    setState(() {
      _followers = followers;
      _following = following;
      _joinedIds
        ..clear()
        ..addAll(joined);
      _loadingFollowers = false;
      _loadingFollowing = false;
    });
  }

  Future<void> _toggleJoin(UserModel target) async {
    if (target.uid == ref.read(authServiceProvider).currentUser?.uid) return;
    if (_actionLoading.contains(target.uid)) return;

    final ok = await ensureParticipationAccess(context, ref);
    if (!ok || !mounted) return;

    final me = ref.read(authServiceProvider).currentUser?.uid;
    if (me == null || me == target.uid) return;

    setState(() => _actionLoading.add(target.uid));
    try {
      final firestore = ref.read(firestoreServiceProvider);
      final joined = _joinedIds.contains(target.uid);
      if (joined) {
        await firestore.unfollow(target.uid, me);
        if (mounted) setState(() => _joinedIds.remove(target.uid));
      } else {
        await firestore.follow(target.uid, me);
        if (mounted) setState(() => _joinedIds.add(target.uid));
        final actor = ref.read(currentUserProvider).value;
        final actorName = actor?.displayName.isNotEmpty == true
            ? actor!.displayName
            : (actor?.username ?? '');
        unawaited(
          PushNotifyService(firestore: firestore).notifyUser(
            targetUid: target.uid,
            actorName: actorName,
            type: PushNotifyType.follow,
            route: '/user/$me',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _actionLoading.remove(target.uid));
    }
  }

  Widget _buildList({
    required bool loading,
    required List<UserModel>? users,
    required String emptyLabel,
  }) {
    if (loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.accentBright),
      );
    }
    final list = users ?? const <UserModel>[];
    if (list.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            emptyLabel,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    }

    final me = ref.watch(authStateProvider).value?.uid;
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final user = list[index];
        final isMe = me == user.uid;
        final joined = _joinedIds.contains(user.uid);
        final busy = _actionLoading.contains(user.uid);
        return CirclePlayerCard(
          user: user,
          onTap: () => context.push('/user/${user.uid}'),
          trailing: isMe
              ? null
              : TextButton(
                  onPressed: busy ? null : () => _toggleJoin(user),
                  child: busy
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          joined
                              ? context.l10n.unfollow
                              : context.l10n.follow,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                            color: joined
                                ? AppColors.textSecondary
                                : AppColors.accentBright,
                          ),
                        ),
                ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return GradientScaffold(
      appBar: AppBar(
        title: Text(l10n.followers),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: AppColors.accentBright,
          labelColor: AppColors.accentBright,
          unselectedLabelColor: AppColors.textSecondary,
          tabs: [
            Tab(text: l10n.followers),
            Tab(text: l10n.following),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _buildList(
            loading: _loadingFollowers,
            users: _followers,
            emptyLabel: l10n.emptyCircle,
          ),
          _buildList(
            loading: _loadingFollowing,
            users: _following,
            emptyLabel: l10n.emptyFollowing,
          ),
        ],
      ),
    );
  }
}
