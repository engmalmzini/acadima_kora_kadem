import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

/// تنزيل فيديوهات منشورات المجتمع من Hostinger إلى كاش محلي ثم التشغيل عبر video_player.
class CommunityVideoCacheService {
  CommunityVideoCacheService._();

  static const _minValidBytes = 8 * 1024;
  static const _cacheSubdir = 'community_videos';

  static Directory? _cacheDir;
  static final Map<String, Completer<File>> _inflight = {};

  static Future<Directory> _dir() async {
    if (_cacheDir != null) return _cacheDir!;
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/$_cacheSubdir');
    if (!dir.existsSync()) {
      await dir.create(recursive: true);
    }
    _cacheDir = dir;
    return dir;
  }

  static String cacheKeyForUrl(String url) {
    final bytes = utf8.encode(url.trim());
    // FNV-1a 64-bit — مفتاح ثابت بدون حزمة crypto.
    var hash = 0xcbf29ce484222325;
    for (final b in bytes) {
      hash ^= b;
      hash = (hash * 0x100000001b3) & 0xFFFFFFFFFFFFFFFF;
    }
    return hash.toRadixString(16).padLeft(16, '0');
  }

  static Future<File> cacheFileForUrl(String url) async {
    final dir = await _dir();
    return File('${dir.path}/${cacheKeyForUrl(url)}.mp4');
  }

  /// يتحقق أن الملف MP4 حقيقي (ليس صفحة 404 HTML) دون حجب الخيط الرئيسي.
  static Future<bool> isValidMp4(File file) async {
    if (!await file.exists()) return false;
    final len = await file.length();
    if (len < _minValidBytes) return false;
    RandomAccessFile? raf;
    try {
      raf = await file.open(mode: FileMode.read);
      final header = Uint8List(12);
      final read = await raf.readInto(header);
      if (read < 8) return false;
      return header[4] == 0x66 &&
          header[5] == 0x74 &&
          header[6] == 0x79 &&
          header[7] == 0x70;
    } catch (_) {
      return false;
    } finally {
      try {
        await raf?.close();
      } catch (_) {}
    }
  }

  /// يعيد ملفاً محلياً جاهزاً للتشغيل (من الكاش أو بعد التنزيل).
  static Future<File> resolvePlayableFile(
    String url, {
    void Function(double progress)? onProgress,
  }) async {
    final trimmed = url.trim();
    if (trimmed.isEmpty) {
      throw StateError('empty video url');
    }

    final cached = await cacheFileForUrl(trimmed);
    if (await isValidMp4(cached)) {
      onProgress?.call(1);
      return cached;
    }
    if (await cached.exists()) {
      try {
        await cached.delete();
      } catch (_) {}
    }

    final key = cacheKeyForUrl(trimmed);
    final existing = _inflight[key];
    if (existing != null) {
      return existing.future;
    }

    final completer = Completer<File>();
    _inflight[key] = completer;

    try {
      final file = await _download(trimmed, cached, onProgress: onProgress);
      completer.complete(file);
      return file;
    } catch (e, st) {
      completer.completeError(e, st);
      rethrow;
    } finally {
      _inflight.remove(key);
    }
  }

  static Future<File> _download(
    String url,
    File dest, {
    void Function(double progress)? onProgress,
  }) async {
    final part = File('${dest.path}.part');
    if (part.existsSync()) {
      try {
        await part.delete();
      } catch (_) {}
    }

    debugPrint('[CommunityVideo] تنزيل: $url');
    final client = http.Client();
    try {
      final request = http.Request('GET', Uri.parse(url));
      final response = await client.send(request).timeout(
            const Duration(seconds: 60),
          );
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException(
          'HTTP ${response.statusCode}',
          uri: Uri.parse(url),
        );
      }

      final total = response.contentLength ?? 0;
      var received = 0;
      var lastProgressMs = 0;
      final sink = part.openWrite();
      try {
        await for (final chunk in response.stream) {
          sink.add(chunk);
          received += chunk.length;
          if (total > 0) {
            final now = DateTime.now().millisecondsSinceEpoch;
            if (now - lastProgressMs >= 250) {
              lastProgressMs = now;
              onProgress?.call((received / total).clamp(0.0, 1.0));
            }
          }
        }
        await sink.flush();
      } finally {
        await sink.close();
      }

      if (!await isValidMp4(part)) {
        try {
          await part.delete();
        } catch (_) {}
        throw StateError('downloaded file is not a valid mp4');
      }

      if (await dest.exists()) {
        try {
          await dest.delete();
        } catch (_) {}
      }
      await part.rename(dest.path);
      onProgress?.call(1);
      debugPrint(
        '[CommunityVideo] جاهز '
        '(${((await dest.length()) / 1024).toStringAsFixed(1)} KB)',
      );
      return dest;
    } finally {
      client.close();
    }
  }
}
