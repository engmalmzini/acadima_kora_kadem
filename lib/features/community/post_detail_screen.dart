import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_decorations.dart';
import '../../core/utils/validators.dart';
import '../../l10n/app_localizations.dart';
import '../../models/comment_model.dart';
import '../../models/post_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/push_notify_service.dart';
import 'guest_participation_gate.dart';
import '../../features/auth/guest_posts_claim_flow.dart';
import '../shared/widgets/admob_native_ad.dart';
import '../shared/widgets/admob_top_banner.dart';
import '../shared/widgets/gradient_scaffold.dart';
import '../shared/widgets/guest_badge_widget.dart';
import '../shared/widgets/cached_network_video.dart';
import 'widgets/comment_widget.dart';
import 'widgets/post_like_button.dart';

class PostDetailScreen extends ConsumerStatefulWidget {
  final String postId;

  const PostDetailScreen({super.key, required this.postId});

  @override
  ConsumerState<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends ConsumerState<PostDetailScreen> {
  final _commentController = TextEditingController();
  final _commentFocus = FocusNode();
  PostModel? _post;
  bool _loading = true;
  bool _canEdit = false;
  bool _isSubmittingComment = false;
  CommentModel? _replyingTo;
  bool? _isFollowingAuthor;
  bool _followLoading = false;

  @override
  void initState() {
    super.initState();
    _loadPost();
  }

  @override
  void dispose() {
    _commentController.dispose();
    _commentFocus.dispose();
    super.dispose();
  }

  void _startReply(CommentModel comment) {
    setState(() => _replyingTo = comment);
    _commentFocus.requestFocus();
  }

  void _cancelReply() {
    setState(() => _replyingTo = null);
  }

  Future<void> _loadPost() async {
    final post =
        await ref.read(firestoreServiceProvider).getPost(widget.postId);
    var canEdit = false;
    bool? following;
    if (post != null) {
      final firebaseUser = ref.read(authServiceProvider).currentUser;
      if (firebaseUser != null && post.authorUid == firebaseUser.uid) {
        canEdit = true;
      } else if (await canEditGuestPost(ref, post)) {
        canEdit = true;
      }
      final authorUid = post.authorUid;
      if (firebaseUser != null &&
          authorUid != null &&
          authorUid.isNotEmpty &&
          authorUid != firebaseUser.uid) {
        following = await ref
            .read(firestoreServiceProvider)
            .isFollowing(authorUid, firebaseUser.uid);
      }
    }
    if (mounted) {
      setState(() {
        _post = post;
        _canEdit = canEdit;
        _isFollowingAuthor = following;
        _loading = false;
      });
    }
  }

  void _openAuthorProfile() {
    final uid = _post?.authorUid;
    if (uid == null || uid.isEmpty) return;
    context.push('/user/$uid');
  }

  bool _canShowFollowButton(PostModel post) {
    final authorUid = post.authorUid;
    if (authorUid == null || authorUid.isEmpty) return false;
    final me = ref.read(authServiceProvider).currentUser?.uid;
    if (me != null && me == authorUid) return false;
    return true;
  }

  Future<void> _toggleFollowAuthor() async {
    final post = _post;
    final authorUid = post?.authorUid;
    if (authorUid == null ||
        authorUid.isEmpty ||
        _followLoading) {
      return;
    }

    final meBefore = ref.read(authServiceProvider).currentUser?.uid;
    if (meBefore == authorUid) return;

    final ok = await ensureParticipationAccess(context, ref);
    if (!ok || !mounted) return;

    final me = ref.read(authServiceProvider).currentUser?.uid;
    if (me == null || me == authorUid) return;

    setState(() => _followLoading = true);
    try {
      final firestore = ref.read(firestoreServiceProvider);
      final wasFollowing = _isFollowingAuthor == true;
      if (wasFollowing) {
        await firestore.unfollow(authorUid, me);
      } else {
        await firestore.follow(authorUid, me);
        final actor = ref.read(currentUserProvider).value;
        final actorName = actor?.displayName.isNotEmpty == true
            ? actor!.displayName
            : (actor?.username ?? '');
        unawaited(
          PushNotifyService(firestore: firestore).notifyUser(
            targetUid: authorUid,
            actorName: actorName,
            type: PushNotifyType.follow,
            route: '/user/$me',
          ),
        );
      }
      if (mounted) {
        setState(() => _isFollowingAuthor = !wasFollowing);
      }
    } finally {
      if (mounted) setState(() => _followLoading = false);
    }
  }

  Future<void> _makePublic() async {
    final post = _post;
    if (post == null || post.isPublished) return;
    await ref.read(firestoreServiceProvider).publishPost(post.id);
    await _loadPost();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.ratingMadePublic)),
    );
  }

  Future<void> _editPost() async {
    final post = _post;
    if (post == null) return;

    final l10n = context.l10n;
    final controller = TextEditingController(text: post.content);
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(l10n.editPost),
        content: TextField(
          controller: controller,
          maxLines: 5,
          decoration: InputDecoration(hintText: l10n.postText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.save),
          ),
        ],
      ),
    );

    if (saved != true || controller.text.trim().isEmpty) {
      controller.dispose();
      return;
    }

    final linkError = Validators.postContent(controller.text, l10n);
    if (linkError != null) {
      controller.dispose();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(linkError)),
        );
      }
      return;
    }

    await ref.read(firestoreServiceProvider).updatePostContent(
          widget.postId,
          controller.text.trim(),
        );
    controller.dispose();
    await _loadPost();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(context.l10n.postUpdated),
        ),
      );
    }
  }

  Future<void> _addComment() async {
    if (_isSubmittingComment) return;

    final text = _commentController.text.trim();
    if (text.isEmpty) return;

    final l10n = context.l10n;
    _isSubmittingComment = true;
    _commentController.clear();
    final replyingTo = _replyingTo;
    setState(() => _replyingTo = null);

    try {
      final ok = await ensureParticipationAccess(context, ref);
      if (!ok || !mounted) {
        _commentController.text = text;
        return;
      }

      final authService = ref.read(authServiceProvider);
      final firebaseUser = authService.currentUser;
      if (!mounted) {
        _commentController.text = text;
        return;
      }
      final uuid = const Uuid();
      final parentCommentId = replyingTo == null
          ? null
          : (replyingTo.isReply
              ? (replyingTo.parentCommentId ?? replyingTo.id)
              : replyingTo.id);
      // @اسم يظهر عند الرد على رد (وليس على التعليق الرئيسي فقط)
      final replyToName = (replyingTo != null && replyingTo.isReply)
          ? replyingTo.displayNameFor(l10n)
          : null;
      final actorProfile = ref.read(currentUserProvider).value;

      final CommentModel comment;
      if (firebaseUser != null) {
        final uname = (actorProfile != null &&
                actorProfile.username.trim().isNotEmpty)
            ? actorProfile.username.trim()
            : (actorProfile != null &&
                    actorProfile.displayName.trim().isNotEmpty
                ? actorProfile.displayName.trim()
                : null);
        comment = CommentModel(
          id: uuid.v4(),
          postId: widget.postId,
          authorUid: firebaseUser.uid,
          authorUsername: uname,
          parentCommentId: parentCommentId,
          replyToName: replyToName,
          content: text,
          authorIsGuest:
              actorProfile?.isGuest == true || authService.isAnonymousGuest,
          createdAt: DateTime.now(),
        );
      } else {
        // المشاركة تتطلب حساب Firebase (ضيف أو كامل) عبر بوابة المشاركة.
        _commentController.text = text;
        return;
      }

      await ref.read(firestoreServiceProvider).addComment(comment);

      final actor = ref.read(currentUserProvider).value;
      final actorName = (comment.guestName != null &&
              comment.guestName!.trim().isNotEmpty)
          ? comment.guestName!.trim()
          : (actor?.displayName.trim().isNotEmpty == true
              ? actor!.displayName.trim()
              : (actor?.username ?? comment.authorUsername ?? '').trim());
      final route = '/post/${widget.postId}';
      final isReply = comment.parentCommentId != null &&
          comment.parentCommentId!.isNotEmpty;
      if (isReply) {
        final parentAuthorUid = replyingTo?.authorUid;
        if (parentAuthorUid != null &&
            parentAuthorUid.isNotEmpty &&
            parentAuthorUid != comment.authorUid) {
          unawaited(
            PushNotifyService().notifyUser(
              targetUid: parentAuthorUid,
              actorName: actorName,
              type: PushNotifyType.reply,
              route: route,
            ),
          );
        }
      } else {
        final authorUid = _post?.authorUid;
        if (authorUid != null &&
            authorUid.isNotEmpty &&
            authorUid != comment.authorUid) {
          unawaited(
            PushNotifyService().notifyUser(
              targetUid: authorUid,
              actorName: actorName,
              type: PushNotifyType.comment,
              route: route,
            ),
          );
        }
      }

      await _loadPost();
    } catch (e) {
      if (mounted) {
        _commentController.text = text;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.commentSendFailed('$e'))),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmittingComment = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (_loading) {
      return GradientScaffold(
        appBar: AppBar(title: Text(l10n.postDetails)),
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.accentBright),
        ),
      );
    }

    if (_post == null) {
      return GradientScaffold(
        appBar: AppBar(title: Text(l10n.postDetails)),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.post_add_outlined, size: 48, color: AppColors.textMuted),
              const SizedBox(height: 12),
              Text(l10n.postNotFound),
            ],
          ),
        ),
      );
    }

    final post = _post!;
    final hasImage =
        post.mediaUrl != null && post.mediaType == 'image' && post.mediaUrl!.isNotEmpty;
    final hasVideo =
        post.mediaUrl != null && post.mediaType == 'video' && post.mediaUrl!.isNotEmpty;

    return GradientScaffold(
      appBar: AppBar(
        title: Text(l10n.postDetails),
        actions: [
          if (_canEdit && !post.isPublished)
            TextButton(
              onPressed: _makePublic,
              child: Text(l10n.ratingMakePublic),
            ),
          if (_canEdit)
            IconButton(
              icon: const Icon(Icons.edit_rounded),
              tooltip: l10n.editPostTooltip,
              onPressed: _editPost,
            ),
        ],
      ),
      body: Column(
        children: [
          const AdMobTopBanner(),
          if (!post.isPublished && _canEdit)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.rankGold.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.rankGold.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.lock_rounded,
                        color: AppColors.rankGold, size: 18),
                    const SizedBox(width: 8),
                    Expanded(child: Text(l10n.ratingPostPrivate)),
                    TextButton(
                      onPressed: _makePublic,
                      child: Text(l10n.ratingMakePublic),
                    ),
                  ],
                ),
              ),
            ),
          Expanded(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Container(
                      decoration: AppDecorations.glassCard(radius: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                _DetailAvatar(
                                  post: post,
                                  onTap: post.authorUid != null
                                      ? _openAuthorProfile
                                      : null,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: InkWell(
                                    onTap: post.authorUid != null
                                        ? _openAuthorProfile
                                        : null,
                                    borderRadius: BorderRadius.circular(8),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Flexible(
                                              child: Text(
                                                post.displayNameFor(l10n),
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 16,
                                                ),
                                              ),
                                            ),
                                            if (post.isGuest)
                                              const GuestBadgeWidget(),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          timeago.format(
                                            post.createdAt,
                                            locale:
                                                Localizations.localeOf(context)
                                                    .languageCode,
                                          ),
                                          style: TextStyle(
                                            color: AppColors.textMuted,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                if (_canShowFollowButton(post)) ...[
                                  const SizedBox(width: 8),
                                  _FollowChip(
                                    following: _isFollowingAuthor == true,
                                    loading: _followLoading,
                                    onPressed: _toggleFollowAuthor,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          if (post.content.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                              child: Text(
                                post.content,
                                style: TextStyle(
                                  fontSize: 15,
                                  height: 1.55,
                                  color: AppColors.textWhite
                                      .withValues(alpha: 0.92),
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
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          if (hasVideo)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                              child: CachedNetworkVideo(
                                url: post.mediaUrl!,
                                height: 280,
                                autoplay: true,
                                looping: true,
                                muted: false,
                              ),
                            ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                            child: Row(
                              children: [
                                PostLikeButton(
                                  postId: post.id,
                                  authorUid: post.authorUid,
                                  likesCount: post.likesCount,
                                ),
                                const SizedBox(width: 12),
                                _MetaChip(
                                  icon: Icons.chat_bubble_outline_rounded,
                                  label: l10n.commentsCount(post.commentsCount),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SliverToBoxAdapter(
                  child: AdMobNativeAd(
                    templateType: TemplateType.medium,
                    margin: EdgeInsets.fromLTRB(16, 12, 16, 0),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.chat_rounded,
                            color: AppColors.accent,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          l10n.commentsCount(post.commentsCount),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                StreamBuilder<List<CommentModel>>(
                  stream: ref
                      .read(firestoreServiceProvider)
                      .getComments(widget.postId),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: AppColors.accentBright,
                            ),
                          ),
                        ),
                      );
                    }
                    final threads = groupCommentThreads(snapshot.data!);
                    if (threads.isEmpty) {
                      return SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 24,
                            ),
                            decoration: AppDecorations.glassCard(radius: 16),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.chat_bubble_outline_rounded,
                                  size: 32,
                                  color: AppColors.textMuted,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  l10n.noCommentsYet,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                    color: AppColors.textWhite
                                        .withValues(alpha: 0.9),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  l10n.beFirstComment,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }
                    return SliverPadding(
                      padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
                      sliver: SliverList.builder(
                        itemCount: threads.length,
                        itemBuilder: (context, index) {
                          final thread = threads[index];
                          return CommentThreadCard(
                            thread: thread,
                            postId: widget.postId,
                            onReply: _startReply,
                            forceExpanded: _replyingTo != null &&
                                (_replyingTo!.id == thread.parent.id ||
                                    _replyingTo!.parentCommentId ==
                                        thread.parent.id),
                          );
                        },
                      ),
                    );
                  },
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 16)),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(
              12,
              10,
              12,
              MediaQuery.paddingOf(context).bottom + 10,
            ),
            decoration: BoxDecoration(
              color: AppColors.cardBackground.withValues(alpha: 0.95),
              border: Border(
                top: BorderSide(
                  color: AppColors.primaryLight.withValues(alpha: 0.15),
                ),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_replyingTo != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: AppColors.accentBright.withValues(alpha: 0.08),
                      border: Border.all(
                        color: AppColors.accentBright.withValues(alpha: 0.28),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 3,
                          height: 28,
                          decoration: BoxDecoration(
                            color: AppColors.accentBright,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.replyingAsBanner,
                                style: TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                _replyingTo!.displayNameFor(l10n),
                                style: const TextStyle(
                                  color: AppColors.accentBright,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: _cancelReply,
                          color: AppColors.textMuted,
                        ),
                      ],
                    ),
                  ),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _commentController,
                        focusNode: _commentFocus,
                        style: const TextStyle(fontSize: 14),
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) {
                          if (!_isSubmittingComment &&
                              _commentController.text.trim().isNotEmpty) {
                            _addComment();
                          }
                        },
                        decoration: InputDecoration(
                          hintText: _replyingTo != null
                              ? l10n.writeReply
                              : l10n.addComment,
                          hintStyle: TextStyle(color: AppColors.textMuted),
                          filled: true,
                          fillColor:
                              AppColors.cardElevated.withValues(alpha: 0.6),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Material(
                      color: _isSubmittingComment
                          ? AppColors.primary.withValues(alpha: 0.5)
                          : AppColors.primary,
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        onTap: _isSubmittingComment ? null : _addComment,
                        borderRadius: BorderRadius.circular(14),
                        child: SizedBox(
                          width: 48,
                          height: 48,
                          child: _isSubmittingComment
                              ? const Padding(
                                  padding: EdgeInsets.all(12),
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(
                                  Icons.send_rounded,
                                  color: Colors.white,
                                  size: 22,
                                ),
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

class _DetailAvatar extends StatelessWidget {
  final PostModel post;
  final VoidCallback? onTap;

  const _DetailAvatar({required this.post, this.onTap});

  @override
  Widget build(BuildContext context) {
    final avatar = Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppDecorations.accentGradient,
      ),
      child: CircleAvatar(
        radius: 24,
        backgroundColor: AppColors.cardBackground,
        backgroundImage: post.authorPhotoUrl != null
            ? CachedNetworkImageProvider(post.authorPhotoUrl!)
            : null,
        child: post.authorPhotoUrl == null
            ? Icon(Icons.person_rounded, color: AppColors.accent, size: 24)
            : null,
      ),
    );

    if (onTap == null) return avatar;
    return GestureDetector(onTap: onTap, child: avatar);
  }
}

class _FollowChip extends StatelessWidget {
  final bool following;
  final bool loading;
  final VoidCallback onPressed;

  const _FollowChip({
    required this.following,
    required this.loading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Material(
      color: following
          ? AppColors.cardElevated
          : AppColors.accentBright.withValues(alpha: 0.16),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: loading ? null : onPressed,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.accentBright.withValues(alpha: 0.55),
            ),
          ),
          child: loading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(
                  following ? l10n.unfollow : l10n.follow,
                  style: TextStyle(
                    color: AppColors.accentBright,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MetaChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.accent),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
