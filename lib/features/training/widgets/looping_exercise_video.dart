import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../../../l10n/app_localizations.dart';
import '../../../services/exercise_video_service.dart';

/// مشغّل فيديو التمرين (تشغيل تلقائي وتكرار لا نهائي):
/// - Android: VideoView أصلي عبر Hybrid Composition يقرأ ملفاً محلياً
/// - غير Android: video_player
class LoopingExerciseVideo extends StatelessWidget {
  final String assetPath;

  const LoopingExerciseVideo({super.key, required this.assetPath});

  static String videoNameFromAsset(String assetPath) {
    final fileName = assetPath.split('/').last;
    return fileName.replaceAll('.mp4', '');
  }

  @override
  Widget build(BuildContext context) {
    final code = videoNameFromAsset(assetPath);
    return _ExerciseVideoPlayer(
      key: ValueKey(code),
      videoCode: code,
      assetPath: assetPath,
    );
  }
}

class _ExerciseVideoPlayer extends StatefulWidget {
  final String videoCode;
  final String assetPath;

  const _ExerciseVideoPlayer({
    super.key,
    required this.videoCode,
    required this.assetPath,
  });

  @override
  State<_ExerciseVideoPlayer> createState() => _ExerciseVideoPlayerState();
}

class _ExerciseVideoPlayerState extends State<_ExerciseVideoPlayer>
    with WidgetsBindingObserver {
  static const _viewType = 'gk/exercise_video';
  static const _initTimeout = Duration(seconds: 45);

  VideoPlayerController? _flutterController;
  MethodChannel? _nativeChannel;
  StreamSubscription<String>? _statusSub;

  bool _ready = false;
  bool _downloading = false;
  double _downloadProgress = 0;
  String? _error;
  String? _filePath;
  int _initGeneration = 0;
  int _nativeViewId = 0;

  bool get _useNativeAndroid => !kIsWeb && Platform.isAndroid;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _statusSub = ExerciseVideoService.updates.listen((code) {
      if (code != widget.videoCode || !mounted) return;
      final status = ExerciseVideoService.statusOf(code);
      setState(() {
        _downloadProgress = ExerciseVideoService.progressOf(code);
        if (status == VideoLocalStatus.downloading) {
          _downloading = true;
        } else if (status == VideoLocalStatus.failed) {
          _downloading = false;
        }
      });
    });
    unawaited(_bootstrap());
  }

  @override
  void didUpdateWidget(_ExerciseVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoCode != widget.videoCode) {
      unawaited(_bootstrap());
    }
  }

  Future<void> _bootstrap() async {
    final generation = ++_initGeneration;
    await _disposePlayers();
    if (!mounted || generation != _initGeneration) return;

    setState(() {
      _ready = false;
      _downloading = false;
      _downloadProgress = 0;
      _error = null;
      _filePath = null;
    });

    final cached = await ExerciseVideoService.isCached(widget.videoCode);
    if (!mounted || generation != _initGeneration) return;

    if (!cached) {
      setState(() {
        _downloading = true;
        _downloadProgress = ExerciseVideoService.progressOf(widget.videoCode);
      });
      try {
        await ExerciseVideoService.prioritizeDownload(widget.videoCode);
      } catch (e, st) {
        debugPrint('[ExerciseVideo] تنزيل UI ${widget.videoCode}: $e\n$st');
        if (!mounted || generation != _initGeneration) return;
        setState(() {
          _downloading = false;
          _error = e.toString();
        });
        return;
      }
      if (!mounted || generation != _initGeneration) return;
    }

    await _prepareAndPlay(generation: generation);
  }

  /// يجهّز ملفاً محلياً ثم يشغّله عبر VideoView أو video_player.
  Future<void> _prepareAndPlay({int? generation}) async {
    final gen = generation ?? _initGeneration;
    try {
      final file =
          await ExerciseVideoService.resolvePlayableFile(widget.videoCode);
      if (!mounted || gen != _initGeneration) return;

      if (!await ExerciseVideoService.isValidFile(file)) {
        throw StateError('ملف غير صالح: ${file.path}');
      }

      debugPrint(
        '[ExerciseVideo] تشغيل ${widget.videoCode}.mp4 '
        '(${((await file.length()) / 1024).toStringAsFixed(1)} KB) '
        'via ${_useNativeAndroid ? "VideoView" : "video_player"}',
      );

      if (_useNativeAndroid) {
        setState(() {
          _filePath = file.absolute.path;
          _ready = true;
          _error = null;
          _nativeViewId++;
        });
        return;
      }

      await _playWithFlutter(file, gen);
    } catch (e, st) {
      debugPrint('[ExerciseVideo] فشل التشغيل ${widget.videoCode}: $e\n$st');
      if (!mounted || gen != _initGeneration) return;
      setState(() {
        _ready = false;
        _filePath = null;
        _error = e.toString();
      });
    }
  }

  Future<void> _playWithFlutter(File file, int gen) async {
    try {
      final c = VideoPlayerController.asset(
        widget.assetPath,
        videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
      );
      await c.initialize().timeout(_initTimeout);
      if (!mounted || gen != _initGeneration) {
        await c.dispose();
        return;
      }
      await _attachFlutterController(c);
      return;
    } catch (e) {
      debugPrint('[ExerciseVideo] asset فشل، تجربة ملف: $e');
    }

    final c = VideoPlayerController.file(
      file,
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
    );
    await c.initialize().timeout(_initTimeout);
    if (!mounted || gen != _initGeneration) {
      await c.dispose();
      return;
    }
    await _attachFlutterController(c);
  }

  Future<void> _attachFlutterController(VideoPlayerController c) async {
    await _disposeFlutterOnly();
    _flutterController = c;
    await c.setLooping(true);
    await c.setVolume(1);
    setState(() {
      _ready = true;
      _error = null;
    });
    await c.play();
  }

  void _onNativeCreated(int id) {
    _nativeChannel = MethodChannel('gk/exercise_video_$id');
    _nativeChannel!.setMethodCallHandler((call) async {
      if (!mounted) return;
      switch (call.method) {
        case 'onReady':
          setState(() {
            _ready = true;
            _error = null;
          });
        case 'onError':
          debugPrint(
            '[ExerciseVideo] VideoView error ${widget.videoCode}: ${call.arguments}',
          );
          setState(() {
            _ready = false;
            _error = '${call.arguments}';
          });
      }
    });
  }

  Future<void> _disposeFlutterOnly() async {
    final c = _flutterController;
    _flutterController = null;
    if (c != null) {
      try {
        await c.dispose();
      } catch (_) {}
    }
  }

  Future<void> _disposePlayers() async {
    final ch = _nativeChannel;
    _nativeChannel = null;
    if (ch != null) {
      try {
        await ch.invokeMethod('disposePlayer');
      } catch (_) {}
      ch.setMethodCallHandler(null);
    }
    await _disposeFlutterOnly();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      final c = _flutterController;
      if (c != null && c.value.isInitialized) {
        c.play();
      }
      _nativeChannel?.invokeMethod('play').catchError((_) {});
    }
  }

  @override
  void dispose() {
    _initGeneration++;
    _statusSub?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_disposePlayers());
    super.dispose();
  }

  Widget _buildNativeVideo() {
    final path = _filePath!;
    return ColoredBox(
      color: Colors.black,
      child: PlatformViewLink(
        key: ValueKey('nv_${widget.videoCode}_$_nativeViewId'),
        viewType: _viewType,
        surfaceFactory: (context, controller) {
          return AndroidViewSurface(
            controller: controller as AndroidViewController,
            gestureRecognizers: const <Factory<OneSequenceGestureRecognizer>>{},
            hitTestBehavior: PlatformViewHitTestBehavior.opaque,
          );
        },
        onCreatePlatformView: (params) {
          final controller = PlatformViewsService.initSurfaceAndroidView(
            id: params.id,
            viewType: _viewType,
            layoutDirection: TextDirection.ltr,
            creationParams: <String, dynamic>{
              'filePath': path,
              'looping': true,
            },
            creationParamsCodec: const StandardMessageCodec(),
            onFocus: () => params.onFocusChanged(true),
          );
          controller.addOnPlatformViewCreatedListener((id) {
            params.onPlatformViewCreated(id);
            _onNativeCreated(id);
          });
          controller.create();
          return controller;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    if (_ready && _useNativeAndroid && _filePath != null) {
      return _buildNativeVideo();
    }

    if (_ready && _flutterController != null) {
      final c = _flutterController!;
      final videoW = c.value.size.width;
      final videoH = c.value.size.height;
      return ColoredBox(
        color: Colors.black,
        child: SizedBox.expand(
          child: FittedBox(
            fit: BoxFit.cover,
            alignment: Alignment.center,
            child: SizedBox(
              width: videoW > 0 ? videoW : 16,
              height: videoH > 0 ? videoH : 9,
              child: VideoPlayer(c),
            ),
          ),
        ),
      );
    }

    if (_downloading && !_ready) {
      final pct = (_downloadProgress * 100).clamp(0, 99).round();
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 42,
                height: 42,
                child: CircularProgressIndicator(
                  value: _downloadProgress > 0.02 ? _downloadProgress : null,
                  color: Colors.white,
                  strokeWidth: 3,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.downloadingVideo,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 4),
              Text(
                '$pct%',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.videoPlaybackFailed,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => unawaited(_bootstrap()),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(l10n.retry),
              ),
            ],
          ),
        ),
      );
    }

    return const Center(
      child: CircularProgressIndicator(color: Colors.white),
    );
  }
}
