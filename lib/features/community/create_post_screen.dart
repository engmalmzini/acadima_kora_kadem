import 'dart:async';
import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import 'package:video_player/video_player.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/post_categories.dart';
import '../../core/theme/app_decorations.dart';
import '../../core/utils/helpers.dart';
import '../../core/utils/validators.dart';
import '../../l10n/app_localizations.dart';
import '../../models/post_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/guest_provider.dart';
import '../../providers/guest_post_provider.dart';
import '../../services/media_compression_service.dart';
import '../../services/push_notify_service.dart';
import '../../services/storage_service.dart';
import '../shared/widgets/gradient_scaffold.dart';
import 'widgets/post_category_chip.dart';

class CreatePostScreen extends ConsumerStatefulWidget {
  const CreatePostScreen({super.key});

  @override
  ConsumerState<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends ConsumerState<CreatePostScreen> {
  final _contentController = TextEditingController();
  File? _mediaFile;
  File? _uploadReadyFile;
  String _mediaType = 'text';
  String _selectedCategory = PostCategories.defaultCategory;
  bool _isLoading = false;
  bool _isUploading = false;
  double _uploadProgress = 0;

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image == null || !mounted) return;

    final file = File(image.path);
    setState(() {
      _mediaFile = file;
      _uploadReadyFile = null;
      _mediaType = 'image';
    });
    _prepareMediaSilently(file, isVideo: false);
  }

  Future<void> _pickVideo() async {
    final confirmed = await _showVideoWarning();
    if (!confirmed || !mounted) return;

    final picker = ImagePicker();
    final video = await picker.pickVideo(
      source: ImageSource.gallery,
      maxDuration: MediaCompressionService.maxVideoDuration,
    );
    if (video == null || !mounted) return;

    final file = File(video.path);
    setState(() {
      _mediaFile = file;
      _uploadReadyFile = null;
      _mediaType = 'video';
    });
    _prepareMediaSilently(file, isVideo: true);
  }

  Future<void> _prepareMediaSilently(File source, {required bool isVideo}) async {
    try {
      final prepared = isVideo
          ? await MediaCompressionService.compressVideoForUpload(source)
          : await MediaCompressionService.compressImageForUpload(source);
      if (!mounted || _mediaFile?.path != source.path) return;
      setState(() {
        _uploadReadyFile = prepared;
        _mediaFile = prepared;
      });
    } on MediaCompressionException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
      setState(() {
        _mediaFile = null;
        _uploadReadyFile = null;
        _mediaType = 'text';
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isVideo ? context.l10n.mediaPrepFailedVideo : context.l10n.mediaPrepFailedImage,
          ),
        ),
      );
      setState(() {
        _mediaFile = null;
        _uploadReadyFile = null;
        _mediaType = 'text';
      });
    }
  }

  Future<File> _fileForUpload() async {
    if (_uploadReadyFile != null) return _uploadReadyFile!;
    if (_mediaFile == null) {
      throw StateError(AppLocalizations.current.noFileToUpload);
    }
    if (_mediaType == 'video') {
      return MediaCompressionService.compressVideoForUpload(_mediaFile!);
    }
    return MediaCompressionService.compressImageForUpload(_mediaFile!);
  }

  void _clearMedia() {
    setState(() {
      _mediaFile = null;
      _uploadReadyFile = null;
      _mediaType = 'text';
    });
  }

  Future<bool> _showVideoWarning() async {
    final l10n = context.l10n;
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(l10n.videoWarningTitle),
        content: Text(l10n.videoWarningBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.understoodContinue),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _publish() async {
    if (_contentController.text.trim().isEmpty && _mediaFile == null) return;

    final linkError = Validators.postContent(_contentController.text, context.l10n);
    if (linkError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(linkError)),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authService = ref.read(authServiceProvider);
      final firebaseUser = authService.currentUser;
      if (firebaseUser == null) {
        throw StateError(context.l10n.mustLoginOrGuest);
      }

      final user = ref.read(currentUserProvider).value;
      final uuid = const Uuid();
      final postId = uuid.v4();

      String? mediaUrl;
      if (_mediaFile != null) {
        final uploadFile = await _fileForUpload();
        if (!mounted) return;

        setState(() {
          _isUploading = true;
          _uploadProgress = 0;
        });

        mediaUrl = await StorageService().uploadPostMedia(
          postId,
          uploadFile,
          _mediaType,
          onProgress: (progress) {
            if (mounted) setState(() => _uploadProgress = progress);
          },
        );
      }

      final content = _contentController.text.trim();
      final flagged = Helpers.containsSuspiciousContent(content);

      final post = PostModel(
        id: postId,
        authorUid: firebaseUser.uid,
        authorUsername: user?.username ?? user?.displayName,
        authorPhotoUrl: user?.photoUrl,
        authorIsGuest: user?.isGuest ?? authService.isAnonymousGuest,
        content: content,
        mediaUrl: mediaUrl,
        mediaType: _mediaType,
        category: _selectedCategory,
        flaggedByCopyright: flagged,
        createdAt: DateTime.now(),
      );

      final firestore = ref.read(firestoreServiceProvider);
      await firestore.createPost(post);

      final authorUid = post.authorUid;
      if (authorUid != null && authorUid.isNotEmpty) {
        final actorName = (user?.displayName.trim().isNotEmpty == true)
            ? user!.displayName.trim()
            : (user?.username ?? post.displayName);
        unawaited(
          PushNotifyService(firestore: firestore).notifyFollowersOfNewPost(
            authorUid: authorUid,
            actorName: actorName,
            postId: postId,
          ),
        );
      }

      if (user?.isGuest == true || authService.isAnonymousGuest) {
        await ref.read(guestPostServiceProvider).trackGuestPost(postId);
      }
      await firestore.addToAdminQueue(postId, AppLocalizations.current.adminAutoReview);

      if (flagged) {
        await firestore.flagPostCopyright(postId, firebaseUser.uid);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            content: Text(context.l10n.postPublishedReview),
          ),
        );
        context.go('/community');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.postFailed('$e'))),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isUploading = false;
          _uploadProgress = 0;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final user = ref.watch(currentUserProvider).value;
    final guestIdentity = ref.watch(guestIdentityProvider);
    final displayName = user?.username ??
        user?.displayName ??
        guestIdentity?.name ??
        l10n.player;
    final photoUrl = user?.photoUrl;

    return GradientScaffold(
      appBar: AppBar(
        title: Text(l10n.newPostTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: _isUploading ? null : () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: _isUploading ? null : () => context.go('/community'),
          ),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          _UserAvatar(photoUrl: photoUrl),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  displayName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 16,
                                  ),
                                ),
                                Text(
                                  l10n.chooseContentType,
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Container(
                        decoration: AppDecorations.glassCard(radius: 18),
                        child: TextField(
                          controller: _contentController,
                          maxLines: 7,
                          enabled: !_isUploading,
                          onChanged: (_) => setState(() {}),
                          style: const TextStyle(fontSize: 15, height: 1.55),
                          decoration: InputDecoration(
                            hintText: PostCategories.hintForCategory(
                              _selectedCategory,
                              l10n,
                            ),
                            hintStyle: TextStyle(
                              color: AppColors.textMuted,
                              height: 1.55,
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.all(18),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      _MediaSection(
                        mediaFile: _mediaFile,
                        mediaType: _mediaType,
                        enabled: !_isUploading,
                        onPickImage: _pickImage,
                        onPickVideo: _pickVideo,
                        onClear: _clearMedia,
                      ),
                      const SizedBox(height: 22),
                      Text(
                        l10n.postType,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.postTypeHelp,
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: PostCategories.createKeys.map((key) {
                          return PostCategoryChip(
                            categoryKey: key,
                            selected: _selectedCategory == key,
                            onTap: _isUploading
                                ? () {}
                                : () => setState(() => _selectedCategory = key),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.fromLTRB(
                  20,
                  12,
                  20,
                  12 + MediaQuery.paddingOf(context).bottom,
                ),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground.withValues(alpha: 0.95),
                  border: Border(
                    top: BorderSide(
                      color: AppColors.surfaceBorder.withValues(alpha: 0.6),
                    ),
                  ),
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isLoading ||
                            (_contentController.text.trim().isEmpty &&
                                _mediaFile == null) ||
                            Validators.containsUrl(_contentController.text)
                        ? null
                        : _publish,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      disabledBackgroundColor:
                          AppColors.primary.withValues(alpha: 0.35),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: _isLoading && !_isUploading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            l10n.publish,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
          if (_isUploading && _mediaFile != null)
            _UploadProgressOverlay(
              mediaFile: _mediaFile!,
              mediaType: _mediaType,
              progress: _uploadProgress,
            ),
        ],
      ),
    );
  }
}

class _UploadProgressOverlay extends StatelessWidget {
  final File mediaFile;
  final String mediaType;
  final double progress;

  const _UploadProgressOverlay({
    required this.mediaFile,
    required this.mediaType,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isVideo = mediaType == 'video';
    final isFinalizing = progress >= 1.0;
    final label = isFinalizing
        ? l10n.confirmUpload
        : (isVideo ? l10n.uploadingVideo : l10n.uploadingImage);
    final percent = (progress * 100).clamp(0, 100).round();

    return Container(
      color: Colors.black.withValues(alpha: 0.72),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
            decoration: AppDecorations.glassCard(radius: 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(
                    height: 180,
                    width: double.infinity,
                    child: isVideo
                        ? _VideoPreview(file: mediaFile, showControls: false)
                        : Image.file(
                            mediaFile,
                            fit: BoxFit.cover,
                          ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$percent%',
                  style: TextStyle(
                    color: AppColors.accentBright,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: isFinalizing ? null : (progress > 0 ? progress : null),
                    minHeight: 8,
                    backgroundColor: AppColors.cardElevated,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _UserAvatar extends StatelessWidget {
  final String? photoUrl;

  const _UserAvatar({this.photoUrl});

  @override
  Widget build(BuildContext context) {
    final hasPhoto = photoUrl != null && photoUrl!.trim().isNotEmpty;
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppDecorations.accentGradient,
      ),
      child: CircleAvatar(
        radius: 24,
        backgroundColor: AppColors.cardBackground,
        backgroundImage: hasPhoto
            ? CachedNetworkImageProvider(photoUrl!)
            : null,
        child: hasPhoto
            ? null
            : const Icon(
                Icons.person_rounded,
                color: AppColors.accent,
                size: 24,
              ),
      ),
    );
  }
}

class _MediaSection extends StatelessWidget {
  final File? mediaFile;
  final String mediaType;
  final bool enabled;
  final VoidCallback onPickImage;
  final VoidCallback onPickVideo;
  final VoidCallback onClear;

  const _MediaSection({
    required this.mediaFile,
    required this.mediaType,
    required this.enabled,
    required this.onPickImage,
    required this.onPickVideo,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (mediaFile != null) {
      return Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              height: 200,
              width: double.infinity,
              child: mediaType == 'video'
                  ? _VideoPreview(file: mediaFile!, showControls: true)
                  : Image.file(
                      mediaFile!,
                      fit: BoxFit.cover,
                    ),
            ),
          ),
          if (enabled)
            Positioned(
              top: 8,
              left: 8,
              child: Material(
                color: Colors.black.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(20),
                child: InkWell(
                  onTap: onClear,
                  borderRadius: BorderRadius.circular(20),
                  child: const Padding(
                    padding: EdgeInsets.all(6),
                    child: Icon(
                      Icons.close_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(
          child: _MediaAddTile(
            icon: Icons.image_rounded,
            label: l10n.imageLabel,
            enabled: enabled,
            onTap: onPickImage,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _MediaAddTile(
            icon: Icons.videocam_rounded,
            label: l10n.videoLabel,
            enabled: enabled,
            onTap: onPickVideo,
          ),
        ),
      ],
    );
  }
}

class _VideoPreview extends StatefulWidget {
  final File file;
  final bool showControls;

  const _VideoPreview({
    required this.file,
    this.showControls = true,
  });

  @override
  State<_VideoPreview> createState() => _VideoPreviewState();
}

class _VideoPreviewState extends State<_VideoPreview> {
  VideoPlayerController? _controller;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void didUpdateWidget(covariant _VideoPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.file.path != widget.file.path) {
      _controller?.dispose();
      _controller = null;
      _ready = false;
      _init();
    }
  }

  Future<void> _init() async {
    final controller = VideoPlayerController.file(widget.file);
    _controller = controller;
    try {
      await controller.initialize();
      if (!mounted) return;
      await controller.setLooping(true);
      await controller.setVolume(0);
      if (widget.showControls) {
        await controller.play();
      } else {
        await controller.pause();
      }
      if (mounted) setState(() => _ready = true);
    } catch (_) {
      if (mounted) setState(() => _ready = false);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready || _controller == null) {
      return Container(
        color: AppColors.cardElevated,
        child: const Center(
          child: CircularProgressIndicator(
            color: AppColors.accentBright,
            strokeWidth: 2,
          ),
        ),
      );
    }

    final c = _controller!;
    return Stack(
      fit: StackFit.expand,
      children: [
        FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: c.value.size.width,
            height: c.value.size.height,
            child: VideoPlayer(c),
          ),
        ),
        if (!widget.showControls)
          Center(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.45),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.play_arrow_rounded,
                color: Colors.white,
                size: 36,
              ),
            ),
          ),
      ],
    );
  }
}

class _MediaAddTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  const _MediaAddTile({
    required this.icon,
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 100,
          decoration: BoxDecoration(
            color: AppColors.cardElevated.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppColors.surfaceBorder.withValues(alpha: 0.55),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: enabled ? AppColors.accent : AppColors.textMuted,
                size: 28,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: enabled
                      ? AppColors.textSecondary
                      : AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
