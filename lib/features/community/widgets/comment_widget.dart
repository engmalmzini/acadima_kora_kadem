import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/comment_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/push_notify_service.dart';
import '../../shared/widgets/guest_badge_widget.dart';

/// YouTube-inspired comment thread: parent + collapsible replies + thumb likes.
class CommentThreadCard extends ConsumerStatefulWidget {
  final CommentThread thread;
  final String postId;
  final ValueChanged<CommentModel> onReply;
  final bool forceExpanded;

  const CommentThreadCard({
    super.key,
    required this.thread,
    required this.postId,
    required this.onReply,
    this.forceExpanded = false,
  });

  @override
  ConsumerState<CommentThreadCard> createState() => _CommentThreadCardState();
}

class _CommentThreadCardState extends ConsumerState<CommentThreadCard> {
  bool _expanded = false;

  @override
  void initState() {
    super.initState();
    _expanded = true;
  }

  @override
  void didUpdateWidget(covariant CommentThreadCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.forceExpanded && !oldWidget.forceExpanded) {
      _expanded = true;
    }
    if (widget.thread.replyCount > oldWidget.thread.replyCount &&
        widget.thread.replyCount <= 3) {
      _expanded = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final replies = widget.thread.replies;
    final showToggle = replies.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CommentRow(
            comment: widget.thread.parent,
            postId: widget.postId,
            onReply: () => widget.onReply(widget.thread.parent),
          ),
          if (showToggle) ...[
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 48, top: 2),
              child: InkWell(
                onTap: () => setState(() => _expanded = !_expanded),
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _expanded
                            ? Icons.expand_less_rounded
                            : Icons.expand_more_rounded,
                        size: 20,
                        color: AppColors.accentBright,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _expanded
                            ? l10n.hideReplies
                            : l10n.viewReplies(replies.length),
                        style: const TextStyle(
                          color: AppColors.accentBright,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: _expanded
                  ? Padding(
                      padding: const EdgeInsetsDirectional.only(start: 20),
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Container(
                              width: 2,
                              margin: const EdgeInsetsDirectional.only(
                                start: 16,
                                end: 10,
                                top: 4,
                                bottom: 8,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(2),
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    AppColors.accentBright
                                        .withValues(alpha: 0.55),
                                    AppColors.primary.withValues(alpha: 0.15),
                                  ],
                                ),
                              ),
                            ),
                            Expanded(
                              child: Column(
                                children: [
                                  for (final reply in replies)
                                    CommentRow(
                                      comment: reply,
                                      postId: widget.postId,
                                      isReply: true,
                                      onReply: () => widget.onReply(reply),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ],
      ),
    );
  }
}

class CommentRow extends ConsumerStatefulWidget {
  final CommentModel comment;
  final String postId;
  final bool isReply;
  final VoidCallback? onReply;

  const CommentRow({
    super.key,
    required this.comment,
    required this.postId,
    this.isReply = false,
    this.onReply,
  });

  @override
  ConsumerState<CommentRow> createState() => _CommentRowState();
}

class _CommentRowState extends ConsumerState<CommentRow>
    with SingleTickerProviderStateMixin {
  bool? _hasLiked;
  bool _likeLoading = false;
  late int _likesCount;
  late final AnimationController _pop;

  @override
  void initState() {
    super.initState();
    _likesCount = widget.comment.likesCount;
    _pop = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
      lowerBound: 0.85,
      upperBound: 1.18,
      value: 1,
    );
    _loadLikeState();
  }

  @override
  void didUpdateWidget(covariant CommentRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.comment.id != widget.comment.id) {
      _likesCount = widget.comment.likesCount;
      _hasLiked = null;
      _loadLikeState();
    } else if (!_likeLoading &&
        oldWidget.comment.likesCount != widget.comment.likesCount) {
      // Keep optimistic local delta if user already liked, else sync stream.
      if (_hasLiked != true) {
        _likesCount = widget.comment.likesCount;
      } else {
        final remote = widget.comment.likesCount;
        if (remote >= _likesCount) _likesCount = remote;
      }
    }
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  Future<void> _loadLikeState() async {
    final uid = ref.read(authServiceProvider).currentUser?.uid;
    if (uid == null) {
      if (mounted) setState(() => _hasLiked = false);
      return;
    }
    final liked = await ref.read(firestoreServiceProvider).hasLikedComment(
          widget.postId,
          widget.comment.id,
          uid,
        );
    if (mounted) setState(() => _hasLiked = liked);
  }

  Future<void> _toggleLike() async {
    final auth = ref.read(authServiceProvider);
    if (!auth.isSignedIn) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(context.l10n.loginToLikeComments),
          ),
        );
      }
      return;
    }
    if (_likeLoading) return;

    final wasLiked = _hasLiked == true;
    HapticFeedback.selectionClick();
    setState(() {
      _likeLoading = true;
      _hasLiked = !wasLiked;
      _likesCount = (_likesCount + (wasLiked ? -1 : 1)).clamp(0, 1 << 30);
    });
    _pop.forward(from: 0.85).then((_) {
      if (mounted) _pop.reverse();
    });

    try {
      final uid = auth.currentUser!.uid;
      final firestore = ref.read(firestoreServiceProvider);
      if (wasLiked) {
        await firestore.unlikeComment(widget.postId, widget.comment.id, uid);
      } else {
        await firestore.likeComment(widget.postId, widget.comment.id, uid);
        final targetUid = widget.comment.authorUid;
        if (targetUid != null &&
            targetUid.isNotEmpty &&
            targetUid != uid) {
          final actor = ref.read(currentUserProvider).value;
          final actorName = actor?.displayName.isNotEmpty == true
              ? actor!.displayName
              : (actor?.username ?? '');
          unawaited(
            PushNotifyService(firestore: firestore).notifyUser(
              targetUid: targetUid,
              actorName: actorName,
              type: PushNotifyType.likeComment,
              route: '/post/${widget.postId}',
            ),
          );
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _hasLiked = wasLiked;
          _likesCount = (_likesCount + (wasLiked ? 1 : -1)).clamp(0, 1 << 30);
        });
      }
    } finally {
      if (mounted) setState(() => _likeLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final comment = widget.comment;
    final isGuest = comment.showGuestBadge;
    final liked = _hasLiked == true;
    final initial = comment.displayNameFor(l10n).trim().isNotEmpty
        ? comment.displayNameFor(l10n).trim().substring(0, 1).toUpperCase()
        : '?';

    return Padding(
      padding: EdgeInsets.only(
        top: widget.isReply ? 4 : 8,
        bottom: widget.isReply ? 4 : 2,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: widget.isReply ? 30 : 38,
            height: widget.isReply ? 30 : 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppDecorations.accentGradient,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.28),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Text(
              initial,
              style: TextStyle(
                color: AppColors.navyDeep,
                fontWeight: FontWeight.w900,
                fontSize: widget.isReply ? 12 : 14,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  runSpacing: 2,
                  children: [
                    Text(
                      comment.displayNameFor(l10n),
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: widget.isReply ? 12.5 : 13.5,
                      ),
                    ),
                    if (isGuest) const GuestBadgeWidget(),
                    Text(
                      '·  ${timeago.format(
                        comment.createdAt,
                        locale: Localizations.localeOf(context).languageCode,
                      )}',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                if (comment.guestRank != null &&
                    comment.guestRank!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    comment.guestRank!,
                    style: const TextStyle(
                      color: AppColors.rankGold,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
                const SizedBox(height: 5),
                if (comment.replyToName != null &&
                    comment.replyToName!.isNotEmpty)
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '@${comment.replyToName!} ',
                          style: const TextStyle(
                            color: AppColors.accentBright,
                            fontWeight: FontWeight.w800,
                            fontSize: 13.5,
                            height: 1.45,
                          ),
                        ),
                        TextSpan(
                          text: comment.content,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.45,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textWhite.withValues(alpha: 0.92),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Text(
                    comment.content,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.45,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textWhite.withValues(alpha: 0.92),
                    ),
                  ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    ScaleTransition(
                      scale: _pop,
                      child: _ThumbAction(
                        active: liked,
                        count: _likesCount,
                        loading: _likeLoading,
                        onTap: _toggleLike,
                      ),
                    ),
                    const SizedBox(width: 4),
                    if (widget.onReply != null)
                      TextButton(
                        onPressed: widget.onReply,
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.textSecondary,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          l10n.reply,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ThumbAction extends StatelessWidget {
  final bool active;
  final int count;
  final bool loading;
  final VoidCallback onTap;

  const _ThumbAction({
    required this.active,
    required this.count,
    required this.loading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.accentBright : AppColors.textSecondary;
    return Material(
      color: active
          ? AppColors.accentBright.withValues(alpha: 0.12)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: loading ? null : onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (loading)
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: color,
                  ),
                )
              else
                Icon(
                  active
                      ? Icons.thumb_up_alt_rounded
                      : Icons.thumb_up_alt_outlined,
                  size: 17,
                  color: color,
                ),
              if (count > 0) ...[
                const SizedBox(width: 5),
                Text(
                  '$count',
                  style: TextStyle(
                    color: color,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Legacy alias used by older call sites.
@Deprecated('Use CommentThreadCard / CommentRow')
class CommentWidget extends StatelessWidget {
  final CommentModel comment;
  final String postId;
  final bool isReply;
  final VoidCallback? onReply;

  const CommentWidget({
    super.key,
    required this.comment,
    required this.postId,
    this.isReply = false,
    this.onReply,
  });

  @override
  Widget build(BuildContext context) {
    return CommentRow(
      comment: comment,
      postId: postId,
      isReply: isReply,
      onReply: onReply,
    );
  }
}
