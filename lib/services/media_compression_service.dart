import 'dart:io';
import 'dart:typed_data';

import '../l10n/app_localizations.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_compress/video_compress.dart';

/// ضغط صور وفيديوهات المنشورات قبل الرفع.
class MediaCompressionService {
  MediaCompressionService._();

  static const int maxImageBytes = 200 * 1024;
  static const int maxVideoBytes = 10 * 1024 * 1024;
  static const Duration maxVideoDuration = Duration(minutes: 1);

  static Future<File> compressImageForUpload(File source) async {
    final originalSize = await source.length();
    if (originalSize <= maxImageBytes) {
      return source;
    }

    var maxSide = 2048;
    Uint8List? best;

    while (maxSide >= 480) {
      var low = 12;
      var high = 92;

      while (low <= high) {
        final quality = (low + high) ~/ 2;
        final bytes = await FlutterImageCompress.compressWithFile(
          source.absolute.path,
          minWidth: maxSide,
          minHeight: maxSide,
          quality: quality,
          format: CompressFormat.jpeg,
          keepExif: false,
        );
        if (bytes == null) {
          high = quality - 1;
          continue;
        }
        if (bytes.length <= maxImageBytes) {
          best = bytes;
          low = quality + 1;
        } else {
          high = quality - 1;
        }
      }

      if (best != null) {
        return _writeTempFile(best, '.jpg');
      }
      maxSide = (maxSide * 0.72).round();
    }

    // محاولة أخيرة بأقصى ضغط
    final fallback = await FlutterImageCompress.compressWithFile(
      source.absolute.path,
      minWidth: 480,
      minHeight: 480,
      quality: 10,
      format: CompressFormat.jpeg,
      keepExif: false,
    );
    if (fallback != null && fallback.length <= maxImageBytes) {
      return _writeTempFile(fallback, '.jpg');
    }

    throw MediaCompressionException(
      AppLocalizations.current.compressImageFailed,
    );
  }

  static Future<File> compressVideoForUpload(File source) async {
    final info = await VideoCompress.getMediaInfo(source.path);
    final durationMs = info.duration ?? 0;
    if (durationMs > maxVideoDuration.inMilliseconds) {
      throw MediaCompressionException(
        AppLocalizations.current.videoTooLong,
      );
    }

    final size = await source.length();

    // دائماً نُعيد الترميز إلى MP4 متوافق (مثل فيديوهات التمارين)
    // حتى لو كان الحجم صغيراً — لأن بعض الهواتف تُنتج HEVC/MOV.
    final qualities = <VideoQuality>[
      if (size <= maxVideoBytes) VideoQuality.MediumQuality,
      VideoQuality.MediumQuality,
      VideoQuality.LowQuality,
      VideoQuality.Res640x480Quality,
      VideoQuality.Res960x540Quality,
    ];

    File? smallest;
    var smallestSize = size;
    Object? lastError;

    for (final quality in qualities) {
      try {
        final result = await VideoCompress.compressVideo(
          source.path,
          quality: quality,
          deleteOrigin: false,
          includeAudio: true,
        );
        final file = result?.file;
        if (file == null) continue;

        final compressedSize = await file.length();
        final pathLower = file.path.toLowerCase();
        final looksMp4 =
            pathLower.endsWith('.mp4') || pathLower.endsWith('.temp');

        if (compressedSize <= maxVideoBytes && looksMp4) {
          // إن لم ينتهِ بـ .mp4 انسخه بامتداد mp4
          if (!pathLower.endsWith('.mp4')) {
            return _copyAsMp4(file);
          }
          return file;
        }
        if (compressedSize < smallestSize) {
          smallest = file;
          smallestSize = compressedSize;
        }
      } catch (e) {
        lastError = e;
      }
    }

    if (smallest != null && smallestSize <= maxVideoBytes) {
      final pathLower = smallest.path.toLowerCase();
      if (!pathLower.endsWith('.mp4')) {
        return _copyAsMp4(smallest);
      }
      return smallest;
    }

    throw MediaCompressionException(
      lastError != null
          ? AppLocalizations.current.videoProcessFailed
          : AppLocalizations.current.compressVideoFailed,
    );
  }

  static Future<File> _copyAsMp4(File source) async {
    final dir = await getTemporaryDirectory();
    final dest = File(
      '${dir.path}/community_${DateTime.now().millisecondsSinceEpoch}.mp4',
    );
    await source.copy(dest.path);
    return dest;
  }

  static Future<void> disposeVideoCompressor() async {
    await VideoCompress.deleteAllCache();
  }

  static Future<File> _writeTempFile(Uint8List bytes, String ext) async {
    final dir = await getTemporaryDirectory();
    final path =
        '${dir.path}/compressed_${DateTime.now().millisecondsSinceEpoch}$ext';
    final file = File(path);
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }
}

class MediaCompressionException implements Exception {
  final String message;
  const MediaCompressionException(this.message);

  @override
  String toString() => message;
}
