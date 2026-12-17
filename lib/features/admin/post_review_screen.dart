import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_colors.dart';
import '../../core/theme/app_decorations.dart';
import '../../l10n/app_localizations.dart';
import '../../models/post_model.dart';
import '../../services/admin_service.dart';
import '../community/widgets/post_category_chip.dart';
import '../shared/widgets/guest_badge_widget.dart';
import '../shared/widgets/cached_network_video.dart';

class PostReviewScreen extends StatefulWidget {
  final String postId;

  const PostReviewScreen({super.key, required this.postId});

  @override
  State<PostReviewScreen> createState() => _PostReviewScreenState();
}

class _PostReviewScreenState extends State<PostReviewScreen> {
  final _adminService = AdminService();
  PostModel? _post;
  bool _loading = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final post = await _adminService.getPost(widget.postId);
    if (mounted) {
      setState(() {
        _post = post;
        _loading = false;
      });
    }
  }

  Future<void> _approve() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await _adminService.approvePost(widget.postId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.postKept)),
      );
      Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _remove() async {
    if (_busy) return;
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deletePost),
        content: Text(
          Localizations.localeOf(context).languageCode == 'ar'
              ? 'هل تريد حذف هذا المنشور نهائياً من المراجعة؟'
              : 'Delete this post from review permanently?',
        ),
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
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    try {
      await _adminService.removePost(widget.postId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.postDeleted)),
      );
      Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _formatTime(DateTime date) {
    try {
      return DateFormat.yMMMd(
        Localizations.localeOf(context).toString(),
      ).add_jm().format(date.toLocal());
    } catch (_) {
      return date.toLocal().toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Container(
      decoration: const BoxDecoration(gradient: AppDecorations.screenGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(l10n.reviewPost),
          backgroundColor: Colors.transparent,
        ),
        body: _loading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.accentBright),
              )
            : _post == null
                ? Center(child: Text(l10n.postNotFound))
                : Column(
                    children: [
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.rankGold.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: AppColors.rankGold.withValues(
                                    alpha: 0.35,
                                  ),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.policy_rounded,
                                    color: AppColors.rankGold,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      Localizations.localeOf(context)
                                                  .languageCode ==
                                              'ar'
                                          ? 'راجع المحتوى ثم وافق عليه أو احذفه'
                                          : 'Review the content, then approve or delete it',
                                      style: const TextStyle(
                                        color: AppColors.textWhite,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            _ReviewPostPreview(
                              post: _post!,
                              timeLabel: _formatTime(_post!.createdAt),
                            ),
                          ],
                        ),
                      ),
                      SafeArea(
                        top: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                          child: Row(
                            children: [
                              Expanded(
                                child: FilledButton.icon(
                                  onPressed: _busy ? null : _approve,
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppColors.success,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                  ),
                                  icon: const Icon(Icons.check_rounded),
                                  label: Text(l10n.keepPost),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: FilledButton.icon(
                                  onPressed: _busy ? null : _remove,
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppColors.errorRed,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                  ),
                                  icon: const Icon(Icons.delete_outline_rounded),
                                  label: Text(l10n.deletePost),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }
}

class _ReviewPostPreview extends StatelessWidget {
  const _ReviewPostPreview({
    required this.post,
    required this.timeLabel,
  });

  final PostModel post;
  final String timeLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasMedia =
        post.mediaUrl != null &&
        post.mediaUrl!.isNotEmpty &&
        (post.mediaType == 'image' || post.mediaType == 'video');

    return Container(
      decoration: AppDecorations.glassCard(radius: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppDecorations.accentGradient,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: post.authorPhotoUrl != null
                      ? CachedNetworkImage(
                          imageUrl: post.authorPhotoUrl!,
                          fit: BoxFit.cover,
                          errorWidget: (_, __, ___) => const Icon(
                            Icons.person_rounded,
                            color: Colors.white,
                          ),
                        )
                      : Icon(
                          post.isGuest
                              ? Icons.person_outline_rounded
                              : Icons.sports_soccer_rounded,
                          color: Colors.white,
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              post.displayNameFor(l10n),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                                color: AppColors.textWhite,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (post.isGuest) const GuestBadgeWidget(),
                          const SizedBox(width: 6),
                          PostCategoryBadge(categoryKey: post.category),
                        ],
                      ),
                      const SizedBox(height: 4),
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
              ],
            ),
          ),
          if (post.flaggedByCopyright)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.errorRed.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.errorRed.withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  '⚠️ ${l10n.postCopyrightFlag}',
                  style: const TextStyle(
                    color: AppColors.errorRed,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          if (post.content.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Text(
                post.content,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.55,
                  color: AppColors.textWhite.withValues(alpha: 0.92),
                ),
              ),
            ),
          if (hasMedia)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
              child: post.mediaType == 'video'
                  ? CachedNetworkVideo(
                      url: post.mediaUrl!,
                      height: 240,
                      autoplay: false,
                      looping: true,
                      muted: true,
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: CachedNetworkImage(
                        imageUrl: post.mediaUrl!,
                        height: 240,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(
                          height: 240,
                          color: AppColors.cardElevated,
                          child: const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.accent,
                              strokeWidth: 2,
                            ),
                          ),
                        ),
                        errorWidget: (_, __, ___) => Container(
                          height: 240,
                          color: AppColors.cardElevated,
                          child: const Icon(
                            Icons.broken_image_outlined,
                            color: AppColors.textMuted,
                            size: 40,
                          ),
                        ),
                      ),
                    ),
            ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.cardElevated.withValues(alpha: 0.45),
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.favorite_border_rounded,
                  size: 16,
                  color: AppColors.errorRed.withValues(alpha: 0.85),
                ),
                const SizedBox(width: 4),
                Text(
                  '${post.likesCount}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(width: 14),
                const Icon(
                  Icons.chat_bubble_outline_rounded,
                  size: 16,
                  color: AppColors.accent,
                ),
                const SizedBox(width: 4),
                Text(
                  '${post.commentsCount}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
