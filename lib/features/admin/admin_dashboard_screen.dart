import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_colors.dart';
import '../../core/theme/app_decorations.dart';
import '../../l10n/app_localizations.dart';
import '../../models/admin_queue_model.dart';
import '../../models/post_model.dart';
import '../../models/user_model.dart';
import '../../providers/admin_session_provider.dart';
import '../../providers/app_config_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/admin_service.dart';
import '../community/widgets/post_card.dart';
import '../shared/widgets/position_icon.dart';
import 'post_review_screen.dart';

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  final _admin = AdminService();
  bool _loading = true;
  String? _error;
  List<PostModel> _posts = [];
  List<UserModel> _users = [];
  var _queue = <AdminQueueItem>[];
  final Map<String, PostModel> _queuePosts = {};

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 4, vsync: this);
    _loadAll();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    Object? postsError;
    Object? usersError;
    Object? queueError;

    try {
      _posts = await _admin.listPosts();
    } catch (e) {
      postsError = e;
      _posts = [];
    }

    try {
      _users = await _admin.listUsers();
    } catch (e) {
      usersError = e;
      _users = [];
    }

    try {
      _queue = await _admin.getPendingQueue();
      _queuePosts.clear();
      await Future.wait(
        _queue.map((item) async {
          try {
            final post = await _admin.getPost(item.postId);
            if (post != null) _queuePosts[item.postId] = post;
          } catch (_) {}
        }),
      );
    } catch (e) {
      queueError = e;
      _queue = [];
      _queuePosts.clear();
    }

    if (!mounted) return;

    final failures = <String>[];
    if (postsError != null) failures.add('posts: $postsError');
    if (usersError != null) failures.add('users: $usersError');
    if (queueError != null) failures.add('queue: $queueError');

    setState(() {
      _loading = false;
      _error = failures.isEmpty ? null : failures.join('\n');
    });
  }

  Future<void> _logout() async {
    await ref.read(adminSessionProvider.notifier).logout();
    if (!mounted) return;
    final stillSignedIn = ref.read(authStateProvider).value != null;
    context.go(stillSignedIn ? '/settings' : '/login');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final appConfig = ref.watch(appConfigProvider);

    return Container(
      decoration: const BoxDecoration(gradient: AppDecorations.screenGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(l10n.adminDashboard),
          actions: [
            IconButton(
              onPressed: () => context.push('/admin/rating-tests'),
              tooltip: l10n.adminRatingTests,
              icon: const Icon(Icons.military_tech_rounded),
            ),
            IconButton(
              onPressed: _loadAll,
              icon: const Icon(Icons.refresh_rounded),
            ),
            IconButton(
              onPressed: _logout,
              icon: const Icon(Icons.logout_rounded),
            ),
          ],
          bottom: TabBar(
            controller: _tabs,
            isScrollable: true,
            tabs: [
              Tab(text: l10n.adminPendingTab),
              Tab(text: l10n.adminAllPostsTab),
              Tab(text: l10n.adminUsersTab),
              Tab(text: l10n.adminAdsTab),
            ],
          ),
        ),
        body: _loading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.accentBright),
              )
            : _error != null && _posts.isEmpty && _users.isEmpty && _queue.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.adminLoadFailed,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l10n.adminPublishRulesHint,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.accentBright,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _error!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 16),
                          FilledButton(
                            onPressed: _loadAll,
                            child: Text(l10n.retry),
                          ),
                        ],
                      ),
                    ),
                  )
                : TabBarView(
                    controller: _tabs,
                    children: [
                      _QueueTab(
                        items: _queue,
                        postsById: _queuePosts,
                        admin: _admin,
                        onChanged: _loadAll,
                        onOpen: (id) async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PostReviewScreen(postId: id),
                            ),
                          );
                          await _loadAll();
                        },
                      ),
                      _PostsTab(
                        posts: _posts,
                        admin: _admin,
                        onChanged: _loadAll,
                      ),
                      _UsersTab(
                        users: _users,
                        admin: _admin,
                        onChanged: _loadAll,
                      ),
                      _AppControlsTab(
                        adsEnabled: appConfig.adsEnabled,
                        appDisabled: appConfig.appDisabled,
                        onAdsChanged: (value) async {
                          await ref
                              .read(appConfigProvider.notifier)
                              .setAdsEnabled(value);
                        },
                        onAppDisabledChanged: (value) async {
                          await ref
                              .read(appConfigProvider.notifier)
                              .setAppDisabled(value);
                          if (!mounted || !value) return;
                          context.go('/settings');
                        },
                      ),
                    ],
                  ),
      ),
    );
  }
}

class _QueueTab extends StatelessWidget {
  const _QueueTab({
    required this.items,
    required this.postsById,
    required this.admin,
    required this.onOpen,
    required this.onChanged,
  });

  final List<AdminQueueItem> items;
  final Map<String, PostModel> postsById;
  final AdminService admin;
  final ValueChanged<String> onOpen;
  final Future<void> Function() onChanged;

  Future<void> _approve(BuildContext context, String postId) async {
    await admin.approvePost(postId);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.postKept)),
      );
    }
    await onChanged();
  }

  Future<void> _remove(BuildContext context, String postId) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deletePost),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.errorRed),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.deletePost),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await admin.removePost(postId);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.postDeleted)),
      );
    }
    await onChanged();
  }

  String _formatTime(BuildContext context, DateTime date) {
    try {
      return DateFormat.yMMMd(
        Localizations.localeOf(context).toString(),
      ).add_Hm().format(date.toLocal());
    } catch (_) {
      return date.toLocal().toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.verified_outlined,
                size: 48,
                color: AppColors.success.withValues(alpha: 0.85),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.noPendingPosts,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.rankGold.withValues(alpha: 0.18),
                  AppColors.primary.withValues(alpha: 0.12),
                ],
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppColors.rankGold.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.hourglass_top_rounded,
                  color: AppColors.rankGold,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    Localizations.localeOf(context).languageCode == 'ar'
                        ? '${items.length} منشور بانتظار المراجعة'
                        : '${items.length} posts awaiting review',
                    style: const TextStyle(
                      color: AppColors.textWhite,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = items[index];
              final post = postsById[item.postId];
              return _PendingReviewCard(
                item: item,
                post: post,
                timeLabel: _formatTime(context, item.createdAt),
                onOpen: () => onOpen(item.postId),
                onApprove: () => _approve(context, item.postId),
                onRemove: () => _remove(context, item.postId),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _PendingReviewCard extends StatelessWidget {
  const _PendingReviewCard({
    required this.item,
    required this.post,
    required this.timeLabel,
    required this.onOpen,
    required this.onApprove,
    required this.onRemove,
  });

  final AdminQueueItem item;
  final PostModel? post;
  final String timeLabel;
  final VoidCallback onOpen;
  final VoidCallback onApprove;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasMedia =
        post?.mediaUrl != null &&
        post!.mediaUrl!.isNotEmpty &&
        (post!.mediaType == 'image' || post!.mediaType == 'video');

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.cardBackground.withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.rankGold.withValues(alpha: 0.35),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.22),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppDecorations.accentGradient,
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: post?.authorPhotoUrl != null
                          ? CachedNetworkImage(
                              imageUrl: post!.authorPhotoUrl!,
                              fit: BoxFit.cover,
                              errorWidget: (_, __, ___) => const Icon(
                                Icons.person_rounded,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(
                              Icons.person_rounded,
                              color: Colors.white,
                            ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            post?.displayNameFor(l10n) ??
                                l10n.adminQueueItem(item.postId),
                            style: const TextStyle(
                              color: AppColors.textWhite,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            timeLabel,
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.rankGold.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: AppColors.rankGold.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Text(
                        Localizations.localeOf(context).languageCode == 'ar'
                            ? 'قيد المراجعة'
                            : 'Pending',
                        style: const TextStyle(
                          color: AppColors.rankGold,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.errorRed.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.errorRed.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.flag_rounded,
                        color: AppColors.errorRed,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.adminQueueReason(item.reason),
                          style: const TextStyle(
                            color: AppColors.textWhite,
                            fontSize: 12,
                            height: 1.35,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (post != null) ...[
                if (post!.content.trim().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                    child: Text(
                      post!.content,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.textWhite.withValues(alpha: 0.9),
                        fontSize: 13,
                        height: 1.45,
                      ),
                    ),
                  ),
                if (hasMedia)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Stack(
                        children: [
                          CachedNetworkImage(
                            imageUrl: post!.mediaUrl!,
                            height: 150,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            placeholder: (_, __) => Container(
                              height: 150,
                              color: AppColors.cardElevated,
                              child: const Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.accent,
                                  strokeWidth: 2,
                                ),
                              ),
                            ),
                            errorWidget: (_, __, ___) => Container(
                              height: 150,
                              color: AppColors.cardElevated,
                              child: const Icon(
                                Icons.broken_image_outlined,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ),
                          if (post!.mediaType == 'video')
                            Positioned(
                              top: 8,
                              right: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.55),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  l10n.videoLabel,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                if (post!.flaggedByCopyright)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
                    child: Text(
                      '⚠️ ${l10n.postCopyrightFlag}',
                      style: const TextStyle(
                        color: AppColors.errorRed,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ] else
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                  child: Text(
                    l10n.postNotFound,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onOpen,
                        icon: const Icon(Icons.visibility_rounded, size: 18),
                        label: Text(
                          Localizations.localeOf(context).languageCode == 'ar'
                              ? 'مراجعة'
                              : 'Review',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: onApprove,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.success,
                        ),
                        icon: const Icon(Icons.check_rounded, size: 18),
                        label: Text(l10n.keepPost),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: onRemove,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.errorRed,
                        ),
                        icon: const Icon(Icons.delete_outline_rounded, size: 18),
                        label: Text(l10n.deletePost),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PostsTab extends StatelessWidget {
  const _PostsTab({
    required this.posts,
    required this.admin,
    required this.onChanged,
  });

  final List<PostModel> posts;
  final AdminService admin;
  final Future<void> Function() onChanged;

  Future<void> _editPost(BuildContext context, PostModel post) async {
    final l10n = context.l10n;
    final controller = TextEditingController(text: post.content);
    final updated = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.adminEditPost),
        content: TextField(
          controller: controller,
          maxLines: 6,
          decoration: InputDecoration(
            hintText: l10n.adminEditPost,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    if (updated == null) return;
    await admin.updatePost(post.id, {'content': updated});
    await onChanged();
  }

  Future<void> _deletePost(BuildContext context, PostModel post) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deletePost),
        content: Text(
          post.content.trim().isEmpty
              ? l10n.deletePost
              : post.content,
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.errorRed,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.deletePost),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await admin.removePost(post.id);
    await onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final visible = posts.where((p) => !p.isDeleted).toList();
    if (visible.isEmpty) {
      return Center(child: Text(l10n.adminNoPosts));
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
      itemCount: visible.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final post = visible[index];
        return PostCard(
          post: post,
          onAdminEdit: () => _editPost(context, post),
          onAdminDelete: () => _deletePost(context, post),
        );
      },
    );
  }
}

class _UsersTab extends StatefulWidget {
  const _UsersTab({
    required this.users,
    required this.admin,
    required this.onChanged,
  });

  final List<UserModel> users;
  final AdminService admin;
  final Future<void> Function() onChanged;

  @override
  State<_UsersTab> createState() => _UsersTabState();
}

class _UsersTabState extends State<_UsersTab> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<UserModel> get _filtered {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return widget.users;
    return widget.users.where((u) {
      return u.displayName.toLowerCase().contains(q) ||
          u.username.toLowerCase().contains(q) ||
          u.email.toLowerCase().contains(q) ||
          u.uid.toLowerCase().contains(q) ||
          u.position.toLowerCase().contains(q) ||
          u.rank.toLowerCase().contains(q);
    }).toList();
  }

  Future<void> _copy(String label, String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(label)),
    );
  }

  Future<void> _onAction(UserModel user, String action) async {
    final l10n = context.l10n;
    if (action == 'suspend') {
      await widget.admin.suspendUser(user.uid);
      await widget.onChanged();
    } else if (action == 'lift') {
      await widget.admin.liftSuspension(user.uid);
      await widget.onChanged();
    } else if (action == 'edit_name') {
      final controller = TextEditingController(text: user.displayName);
      final updated = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.adminEditUser),
          content: TextField(controller: controller),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, controller.text.trim()),
              child: Text(l10n.save),
            ),
          ],
        ),
      );
      if (updated != null && updated.isNotEmpty) {
        await widget.admin.updateUser(user.uid, {'displayName': updated});
        await widget.onChanged();
      }
    } else if (action == 'copy_email' && user.email.isNotEmpty) {
      await _copy(user.email, user.email);
    } else if (action == 'copy_uid') {
      await _copy(user.uid, user.uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final users = _filtered;

    if (widget.users.isEmpty) {
      return Center(child: Text(l10n.adminNoUsers));
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: TextField(
            controller: _search,
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: Localizations.localeOf(context).languageCode == 'ar'
                  ? 'ابحث بالاسم أو الإيميل أو اسم المستخدم...'
                  : 'Search by name, email, or username...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        _search.clear();
                        setState(() => _query = '');
                      },
                      icon: const Icon(Icons.clear_rounded),
                    ),
              filled: true,
              fillColor: AppColors.cardBackground.withValues(alpha: 0.9),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              '${users.length} / ${widget.users.length}',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        Expanded(
          child: users.isEmpty
              ? Center(child: Text(l10n.adminNoUsers))
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 20),
                  itemCount: users.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final user = users[index];
                    return _AdminUserCard(
                      user: user,
                      onAction: (action) => _onAction(user, action),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _AdminUserCard extends StatelessWidget {
  const _AdminUserCard({
    required this.user,
    required this.onAction,
  });

  final UserModel user;
  final ValueChanged<String> onAction;

  String get _initials {
    final name = user.displayName.trim();
    if (name.isEmpty) {
      final u = user.username.trim();
      return u.isEmpty ? '?' : u[0].toUpperCase();
    }
    final parts =
        name.split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name[0].toUpperCase();
  }

  String _shortDate(BuildContext context) {
    try {
      return DateFormat.yMMMd(Localizations.localeOf(context).toString())
          .format(user.createdAt.toLocal());
    } catch (_) {
      return user.createdAt.toLocal().toString().split(' ').first;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final position = l10n.positionLabel(user.position);
    final hasPhoto = user.photoUrl != null && user.photoUrl!.trim().isNotEmpty;
    final borderColor = user.isSuspended
        ? AppColors.errorRed.withValues(alpha: 0.55)
        : user.isAdmin
            ? AppColors.rankGold.withValues(alpha: 0.55)
            : AppColors.surfaceBorder;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primary.withValues(alpha: 0.9),
                      AppColors.accent.withValues(alpha: 0.75),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.35),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: hasPhoto
                    ? CachedNetworkImage(
                        imageUrl: user.photoUrl!,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => _InitialsAvatar(
                          initials: _initials,
                        ),
                      )
                    : _InitialsAvatar(initials: _initials),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.displayName.trim().isEmpty
                          ? (user.username.isEmpty ? '—' : user.username)
                          : user.displayName,
                      style: const TextStyle(
                        color: AppColors.textWhite,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '@${user.username.isEmpty ? 'player' : user.username}',
                      style: const TextStyle(
                        color: AppColors.accentBright,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    if (user.email.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.mail_outline_rounded,
                            size: 14,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              user.email,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              PopupMenuButton<String>(
                onSelected: onAction,
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'edit_name',
                    child: Text(l10n.adminEditUser),
                  ),
                  if (user.email.isNotEmpty)
                    PopupMenuItem(
                      value: 'copy_email',
                      child: Text(
                        Localizations.localeOf(context).languageCode == 'ar'
                            ? 'نسخ البريد'
                            : 'Copy email',
                      ),
                    ),
                  PopupMenuItem(
                    value: 'copy_uid',
                    child: Text(
                      Localizations.localeOf(context).languageCode == 'ar'
                          ? 'نسخ المعرف'
                          : 'Copy UID',
                    ),
                  ),
                  if (!user.isSuspended)
                    PopupMenuItem(
                      value: 'suspend',
                      child: Text(l10n.adminSuspendUser),
                    ),
                  if (user.isSuspended)
                    PopupMenuItem(
                      value: 'lift',
                      child: Text(l10n.liftSuspension),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _InfoChip(
                icon: Icons.sports_soccer_rounded,
                label: position,
                leading: PositionIcon(
                  positionKey: user.position,
                  size: 16,
                  plain: true,
                ),
              ),
              if (user.rank.isNotEmpty)
                _InfoChip(
                  icon: Icons.emoji_events_rounded,
                  label: '${user.rank} • ${user.rankPoints}',
                  color: AppColors.rankGold,
                ),
              _InfoChip(
                icon: Icons.people_alt_outlined,
                label: '${l10n.followers}: ${user.followersCount}',
              ),
              if (user.isGuest)
                _InfoChip(
                  icon: Icons.person_outline_rounded,
                  label: l10n.guestBadge,
                  color: AppColors.accent,
                ),
              if (user.isAdmin)
                _InfoChip(
                  icon: Icons.shield_rounded,
                  label: 'Admin',
                  color: AppColors.rankGold,
                ),
              if (user.isSuspended)
                _InfoChip(
                  icon: Icons.block_rounded,
                  label: l10n.adminSuspendUser,
                  color: AppColors.errorRed,
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.calendar_month_rounded,
                size: 14,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: 4),
              Text(
                _shortDate(context),
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 11,
                ),
              ),
              const Spacer(),
              Flexible(
                child: Text(
                  l10n.adminUidLabel(
                    user.uid.length > 10
                        ? '${user.uid.substring(0, 8)}…'
                        : user.uid,
                  ),
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 10,
                    fontFamily: 'monospace',
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InitialsAvatar extends StatelessWidget {
  const _InitialsAvatar({required this.initials});

  final String initials;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        initials,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: 20,
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.label,
    this.color,
    this.leading,
  });

  final IconData icon;
  final String label;
  final Color? color;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.accentBright;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: c.withValues(alpha: 0.28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          leading ?? Icon(icon, size: 14, color: c),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: AppColors.textWhite.withValues(alpha: 0.95),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _AppControlsTab extends StatelessWidget {
  const _AppControlsTab({
    required this.adsEnabled,
    required this.appDisabled,
    required this.onAdsChanged,
    required this.onAppDisabledChanged,
  });

  final bool adsEnabled;
  final bool appDisabled;
  final ValueChanged<bool> onAdsChanged;
  final ValueChanged<bool> onAppDisabledChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.adminAdsTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.adminAdsSubtitle,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 24),
          SwitchListTile(
            value: adsEnabled,
            onChanged: onAdsChanged,
            title: Text(l10n.adminAdsEnabledLabel),
            subtitle: Text(
              adsEnabled ? l10n.adminAdsOnHint : l10n.adminAdsOffHint,
            ),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            value: appDisabled,
            onChanged: onAppDisabledChanged,
            title: Text(l10n.adminAppDisabledLabel),
            subtitle: Text(
              appDisabled
                  ? l10n.adminAppDisabledOnHint
                  : l10n.adminAppDisabledOffHint,
            ),
          ),
        ],
      ),
    );
  }
}
