import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../../core/constants/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../../services/community_video_cache_service.dart';

/// مشغّل فيديو منشورات المجتمع عبر ExoPlayer (بدون PlatformView / VideoView).
class CachedNetworkVideo extends StatefulWidget {
  final String url;
  final double height;
  final bool autoplay;
  final bool looping;
  final bool muted;
  final BoxFit fit;

  const CachedNetworkVideo({
    super.key,
    required this.url,
    this.height = 220,
    this.autoplay = true,
    this.looping = true,
    this.muted = true,
    this.fit = BoxFit.cover,
  });

  @override
  State<CachedNetworkVideo> createState() => _CachedNetworkVideoState();
}

class _CachedNetworkVideoState extends State<CachedNetworkVideo>
    with WidgetsBindingObserver {
  static const _initTimeout = Duration(seconds: 20);

  VideoPlayerController? _controller;

  bool _ready = false;
  bool _downloading = false;
  double _progress = 0;
  String? _error;
  int _initGeneration = 0;
  bool _userPaused = false;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.autoplay) {
      _started = true;
      unawaited(_bootstrap());
    }
  }

  @override
  void didUpdateWidget(covariant CachedNetworkVideo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _started = widget.autoplay;
      if (_started) {
        unawaited(_bootstrap());
      } else {
        unawaited(_disposePlayer());
        setState(() {
          _ready = false;
          _error = null;
          _downloading = false;
          _progress = 0;
          _userPaused = false;
        });
      }
    }
  }

  Future<void> _bootstrap() async {
    final generation = ++_initGeneration;
    await _disposePlayer();
    if (!mounted || generation != _initGeneration) return;

    setState(() {
      _ready = false;
      _error = null;
      _downloading = true;
      _progress = 0;
      _userPaused = false;
    });

    try {
      final file = await CommunityVideoCacheService.resolvePlayableFile(
        widget.url,
        onProgress: (p) {
          if (!mounted || generation != _initGeneration) return;
          setState(() {
            _progress = p;
            _downloading = p < 1;
          });
        },
      );
      if (!mounted || generation != _initGeneration) return;

      if (!await CommunityVideoCacheService.isValidMp4(file)) {
        throw StateError('invalid mp4');
      }

      await _play(file, generation);
    } catch (e, st) {
      debugPrint('[CommunityVideo] play failed: $e\n$st');
      if (!mounted || generation != _initGeneration) return;
      setState(() {
        _ready = false;
        _downloading = false;
        _error = e.toString();
      });
    }
  }

  Future<void> _play(File file, int gen) async {
    final c = VideoPlayerController.file(
      file,
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
    );
    await c.initialize().timeout(_initTimeout);
    if (!mounted || gen != _initGeneration) {
      await c.dispose();
      return;
    }
    await _disposePlayer();
    _controller = c;
    await c.setLooping(widget.looping);
    await c.setVolume(widget.muted ? 0 : 1);
    if (!mounted || gen != _initGeneration) {
      await c.dispose();
      _controller = null;
      return;
    }
    setState(() {
      _ready = true;
      _downloading = false;
      _error = null;
    });
    if (!_userPaused) {
      await c.play();
    }
  }

  Future<void> _disposePlayer() async {
    final c = _controller;
    _controller = null;
    if (c != null) {
      try {
        await c.dispose();
      } catch (_) {}
    }
  }

  Future<void> _togglePlay() async {
    if (!_started) {
      _started = true;
      _userPaused = false;
      setState(() {});
      await _bootstrap();
      return;
    }
    final c = _controller;
    if (c == null || !c.value.isInitialized) return;
    if (c.value.isPlaying) {
      _userPaused = true;
      await c.pause();
    } else {
      _userPaused = false;
      await c.play();
    }
    if (mounted) setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return;
    if (state == AppLifecycleState.resumed && !_userPaused) {
      c.play();
    } else if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      c.pause();
    }
  }

  @override
  void dispose() {
    _initGeneration++;
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_disposePlayer());
    super.dispose();
  }

  Widget _buildVideo() {
    final c = _controller!;
    return ColoredBox(
      color: Colors.black,
      child: FittedBox(
        fit: widget.fit,
        clipBehavior: Clip.hardEdge,
        child: SizedBox(
          width: c.value.size.width,
          height: c.value.size.height,
          child: VideoPlayer(c),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final showIdlePlay = !_started && !_downloading && _error == null;

    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (_ready && _controller != null)
              _buildVideo()
            else
              Container(
                color: AppColors.cardElevated,
                child: Center(
                  child: _downloading
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 36,
                              height: 36,
                              child: CircularProgressIndicator(
                                value: _progress > 0.05 ? _progress : null,
                                color: AppColors.accentBright,
                                strokeWidth: 2.5,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              l10n.downloadingVideo,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        )
                      : Icon(
                          showIdlePlay
                              ? Icons.play_circle_fill_rounded
                              : Icons.videocam_off_outlined,
                          color: AppColors.textMuted,
                          size: 48,
                        ),
                ),
              ),
            if (_error != null && !_ready)
              Positioned.fill(
                child: Material(
                  color: Colors.black54,
                  child: InkWell(
                    onTap: () {
                      _started = true;
                      unawaited(_bootstrap());
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.refresh_rounded,
                          color: Colors.white,
                          size: 32,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.videoPlaybackFailed,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            if (showIdlePlay || _ready)
              Positioned(
                left: 10,
                bottom: 10,
                child: Material(
                  color: Colors.black54,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: _togglePlay,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Icon(
                        (!_started || _userPaused)
                            ? Icons.play_arrow_rounded
                            : Icons.pause_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                ),
              ),
            if (showIdlePlay)
              Positioned.fill(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(onTap: _togglePlay),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
