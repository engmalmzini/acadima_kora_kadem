import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/post_model.dart';
import '../../../providers/auth_provider.dart';
import '../../shared/widgets/guest_badge_widget.dart';
import '../../shared/widgets/cached_network_video.dart';
import 'post_category_chip.dart';
import 'post_like_button.dart';

class PostCard extends ConsumerWidget {
  final PostModel post;
  final VoidCallback? onAdminEdit;
  final VoidCallback? onAdminDelete;

  const PostCard({
    super.key,
    required this.post,
    this.onAdminEdit,
    this.onAdminDelete,
  });

  bool get _isAdminMode => onAdminEdit != null || onAdminDelete != null;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final me = ref.watch(authServiceProvider).currentUser?.uid;
    final isOwnerPrivate =
        !post.isPublished && me != null && post.authorUid == me;
    final hasImage =
        post.mediaUrl != null && post.mediaType == 'image' && post.mediaUrl!.isNotEmpty;
    final hasVideo =
        post.mediaUrl != null &&
        post.mediaType == 'video' &&
        post.mediaUrl!.isNotEmpty;

    return Material(
      color: Colors.transparent,
      child: Container(
        decoration: AppDecorations.glassCard(radius: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              onTap: () => context.push('/post/${post.id}'),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                    child: Row(
                      children: [
                        _AuthorAvatar(post: post),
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
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (post.isGuest) const GuestBadgeWidget(),
                                  const SizedBox(width: 6),
                                  PostCategoryBadge(categoryKey: post.category),
                                  if (!post.isPublished) ...[
                                    const SizedBox(width: 6),
                                    _PrivateChip(label: l10n.ratingPostPrivate),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  if (post.guestRank != null &&
                                      post.guestRank!.isNotEmpty) ...[
                                    _RankChip(label: post.guestRank!),
                                    const SizedBox(width: 8),
                                  ],
                                  Text(
                                    timeago.format(
                                      post.createdAt,
                                      locale: Localizations.localeOf(context)
                                          .languageCode,
                                    ),
                                    style: TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (_isAdminMode)
                          PopupMenuButton<String>(
                            tooltip: l10n.adminEditPost,
                            onSelected: (action) {
                              if (action == 'edit') onAdminEdit?.call();
                              if (action == 'delete') onAdminDelete?.call();
                            },
                            itemBuilder: (_) => [
                              if (onAdminEdit != null)
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Text(l10n.adminEditPost),
                                ),
                              if (onAdminDelete != null)
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text(l10n.deletePost),
                                ),
                            ],
                          )
                        else
                          Icon(
                            Icons.chevron_left_rounded,
                            color: AppColors.textMuted,
                            size: 22,
                          ),
                      ],
                    ),
                  ),
                  if (post.content.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: Text(
                        post.content,
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.55,
                          color: AppColors.textWhite.withValues(alpha: 0.92),
                        ),
                      ),
                    ),
                  if (hasImage)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: CachedNetworkImage(
                          imageUrl: post.mediaUrl!,
                          height: 200,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => Container(
                            height: 200,
                            color: AppColors.cardElevated,
                            child: const Center(
                              child: CircularProgressIndicator(
                                color: AppColors.accent,
                                strokeWidth: 2,
                              ),
                            ),
                          ),
                          errorWidget: (_, __, ___) => Container(
                            height: 200,
                            color: AppColors.cardElevated,
                            child: Icon(
                              Icons.broken_image_outlined,
                              color: AppColors.textMuted,
                              size: 40,
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (hasVideo)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                      child: CachedNetworkVideo(
                        url: post.mediaUrl!,
                        height: 220,
                        autoplay: false,
                        looping: true,
                        muted: true,
                      ),
                    ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.cardElevated.withValues(alpha: 0.45),
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(20),
                ),
                border: Border(
                  top: BorderSide(
                    color: AppColors.surfaceBorder.withValues(alpha: 0.5),
                  ),
                ),
              ),
              child: Row(
                children: [
                  PostLikeButton(
                    postId: post.id,
                    authorUid: post.authorUid,
                    likesCount: post.likesCount,
                    compact: true,
                  ),
                  const SizedBox(width: 14),
                  _ActionChip(
                    icon: Icons.chat_bubble_outline_rounded,
                    label: '${post.commentsCount}',
                    color: AppColors.accent,
                    onTap: () => context.push('/post/${post.id}'),
                  ),
                  const Spacer(),
                  if (isOwnerPrivate)
                    TextButton(
                      onPressed: () async {
                        await ref
                            .read(firestoreServiceProvider)
                            .publishPost(post.id);
                      },
                      child: Text(l10n.ratingMakePublic),
                    )
                  else if (_isAdminMode) ...[
                    if (onAdminEdit != null)
                      IconButton(
                        tooltip: l10n.adminEditPost,
                        onPressed: onAdminEdit,
                        icon: const Icon(
                          Icons.edit_rounded,
                          color: AppColors.accentBright,
                          size: 20,
                        ),
                      ),
                    if (onAdminDelete != null)
                      IconButton(
                        tooltip: l10n.deletePost,
                        onPressed: onAdminDelete,
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: AppColors.errorRed,
                          size: 20,
                        ),
                      ),
                  ] else ...[
                    Icon(
                      Icons.bookmark_border_rounded,
                      size: 20,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 14),
                    Icon(
                      Icons.share_outlined,
                      size: 20,
                      color: AppColors.textMuted,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrivateChip extends StatelessWidget {
  const _PrivateChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.rankGold.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.rankGold.withValues(alpha: 0.5)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.rankGold,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _AuthorAvatar extends StatelessWidget {
  final PostModel post;

  const _AuthorAvatar({required this.post});

  @override
  Widget build(BuildContext context) {
    final avatar = Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppDecorations.accentGradient,
      ),
      child: CircleAvatar(
        radius: 22,
        backgroundColor: AppColors.cardBackground,
        backgroundImage: post.authorPhotoUrl != null
            ? CachedNetworkImageProvider(post.authorPhotoUrl!)
            : null,
        child: post.authorPhotoUrl == null
            ? Icon(
                post.isGuest
                    ? Icons.person_outline_rounded
                    : Icons.sports_soccer_rounded,
                color: AppColors.accent,
                size: 22,
              )
            : null,
      ),
    );

    if (post.authorUid == null) return avatar;

    return GestureDetector(
      onTap: () => context.push('/user/${post.authorUid}'),
      child: avatar,
    );
  }
}

class _RankChip extends StatelessWidget {
  final String label;

  const _RankChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.rankGold.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: AppColors.rankGold.withValues(alpha: 0.35),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.rankGold,
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _ActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  const _ActionChip({
    required this.icon,
    required this.label,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 13,
              color: AppColors.textWhite,
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return chip;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: chip,
      ),
    );
  }
}
