import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/post_like_provider.dart';
import '../../../services/push_notify_service.dart';
import '../guest_participation_gate.dart';

/// زر إعجاب المنشور — تحديث فوري (optimistic) من الخلاصة أو صفحة التفاصيل.
class PostLikeButton extends ConsumerStatefulWidget {
  final String postId;
  final String? authorUid;
  final int likesCount;
  final bool compact;

  const PostLikeButton({
    super.key,
    required this.postId,
    this.authorUid,
    required this.likesCount,
    this.compact = false,
  });

  @override
  ConsumerState<PostLikeButton> createState() => _PostLikeButtonState();
}

class _PostLikeButtonState extends ConsumerState<PostLikeButton>
    with SingleTickerProviderStateMixin {
  bool? _hasLiked;
  bool _likeLoading = false;
  late int _likesCount;
  late final AnimationController _pop;

  @override
  void initState() {
    super.initState();
    _likesCount = widget.likesCount;
    _pop = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
      lowerBound: 0.85,
      upperBound: 1.18,
      value: 1,
    );

    final cached = ref.read(postLikeOverridesProvider)[widget.postId];
    if (cached != null) {
      _hasLiked = cached.isLiked;
      _likesCount = cached.likesCount;
    }

    unawaited(_loadLikeState());
  }

  @override
  void didUpdateWidget(covariant PostLikeButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.postId != widget.postId) {
      _likesCount = widget.likesCount;
      _hasLiked = null;
      unawaited(_loadLikeState());
      return;
    }

    final cached = ref.read(postLikeOverridesProvider)[widget.postId];
    if (cached != null) {
      if (_hasLiked != cached.isLiked || _likesCount != cached.likesCount) {
        _hasLiked = cached.isLiked;
        _likesCount = cached.likesCount;
      }
      return;
    }

    if (!_likeLoading && oldWidget.likesCount != widget.likesCount) {
      if (_hasLiked != true) {
        _likesCount = widget.likesCount;
      } else {
        final remote = widget.likesCount;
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
    final liked = await ref
        .read(firestoreServiceProvider)
        .hasLiked(widget.postId, uid);
    if (!mounted) return;

    final cached = ref.read(postLikeOverridesProvider)[widget.postId];
    if (cached != null) {
      setState(() {
        _hasLiked = cached.isLiked;
        _likesCount = cached.likesCount;
      });
      return;
    }

    setState(() => _hasLiked = liked);
  }

  void _publishOverride({required bool isLiked, required int likesCount}) {
    ref.read(postLikeOverridesProvider.notifier).apply(
          widget.postId,
          PostLikeOverride(isLiked: isLiked, likesCount: likesCount),
        );
  }

  Future<void> _toggleLike() async {
    final auth = ref.read(authServiceProvider);
    if (!auth.isSignedIn) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(context.l10n.likeRequiresAccount),
          ),
        );
      }
      return;
    }

    if (_likeLoading) return;

    final ok = await ensureParticipationAccess(context, ref);
    if (!ok || !mounted) return;

    final wasLiked = _hasLiked == true;
    HapticFeedback.selectionClick();

    final nextLiked = !wasLiked;
    final nextCount =
        (_likesCount + (wasLiked ? -1 : 1)).clamp(0, 1 << 30);

    setState(() {
      _likeLoading = true;
      _hasLiked = nextLiked;
      _likesCount = nextCount;
    });
    _publishOverride(isLiked: nextLiked, likesCount: nextCount);

    _pop.forward(from: 0.85).then((_) {
      if (mounted) _pop.reverse();
    });

    try {
      final uid = auth.currentUser!.uid;
      final firestore = ref.read(firestoreServiceProvider);
      if (wasLiked) {
        await firestore.unlikePost(widget.postId, uid);
      } else {
        await firestore.likePost(widget.postId, uid);
        final authorUid = widget.authorUid;
        if (authorUid != null &&
            authorUid.isNotEmpty &&
            authorUid != uid) {
          final actor = ref.read(currentUserProvider).value;
          final actorName = actor?.displayName.isNotEmpty == true
              ? actor!.displayName
              : (actor?.username ?? '');
          unawaited(
            PushNotifyService(firestore: firestore).notifyUser(
              targetUid: authorUid,
              actorName: actorName,
              type: PushNotifyType.likePost,
              route: '/post/${widget.postId}',
            ),
          );
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _hasLiked = wasLiked;
          _likesCount =
              (_likesCount + (wasLiked ? 1 : -1)).clamp(0, 1 << 30);
        });
        _publishOverride(isLiked: wasLiked, likesCount: _likesCount);
      }
    } finally {
      if (mounted) setState(() => _likeLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final override = ref.watch(postLikeOverridesProvider)[widget.postId];
    final liked = override?.isLiked ?? (_hasLiked == true);
    final count = override?.likesCount ?? _likesCount;
    final color = AppColors.errorRed.withValues(alpha: liked ? 1 : 0.85);
    final icon = liked ? Icons.favorite_rounded : Icons.favorite_border_rounded;

    final child = widget.compact
        ? Container(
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
                  '$count',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: AppColors.textWhite,
                  ),
                ),
              ],
            ),
          )
        : Material(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 18, color: color),
                  const SizedBox(width: 6),
                  Text(
                    '$count',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
          );

    return ScaleTransition(
      scale: _pop,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _toggleLike,
          borderRadius: BorderRadius.circular(widget.compact ? 10 : 12),
          child: child,
        ),
      ),
    );
  }
}
