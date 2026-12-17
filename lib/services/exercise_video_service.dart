import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../core/constants/exercise_catalog.dart';
import '../core/constants/hostinger_config.dart';
import '../core/constants/position_keys.dart';
import '../core/constants/training_data.dart';
import '../l10n/app_localizations.dart';
import 'video_playback_error_logger.dart';

enum VideoLocalStatus { ready, downloading, missing, failed }

class _DownloadPaused implements Exception {
  @override
  String toString() => 'download-paused-for-priority';
}

/// تنزيل مرة واحدة من Hostinger + كاش محلي أثناء فتح التطبيق فقط (صامت).
/// يتخطى الجاهز ويكمل الناقص (مع استئناف .part).
/// 1) مهاجم + المركز الحالي
/// 2) بعدها باقي المراكز
class ExerciseVideoService {
  static const _minValidBytes = 8 * 1024;
  static const _cacheSubdir = 'exercise_videos';
  static const _maxConcurrentHttp = 4;

  static Directory? _cacheDir;
  static http.Client? _httpClient;
  static bool _initialized = false;
  static bool _queueRunning = false;
  static bool _queueRestartRequested = false;
  static String? _foregroundCode;
  static String? _pendingPosition;
  static String? _pendingLevel;
  static int? _pendingDay;
  static final Map<String, Completer<File>> _waiters = {};
  static final Map<String, double> _progress = {};
  static final Map<String, VideoLocalStatus> _status = {};
  static final StreamController<String> _updates =
      StreamController<String>.broadcast();

  static Stream<String> get updates => _updates.stream;

  static VideoLocalStatus statusOf(String videoCode) =>
      _status[videoCode] ?? VideoLocalStatus.missing;

  static double progressOf(String videoCode) => _progress[videoCode] ?? 0;

  static http.Client get _client => _httpClient ??= http.Client();

  static Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    try {
      await cacheDirectory();
      debugPrint('[ExerciseVideo] جاهز (تنزيل صامت أثناء فتح التطبيق)');
    } catch (e, st) {
      debugPrint('[ExerciseVideo] تهيئة فشلت: $e\n$st');
    }
  }

  static Future<Directory> cacheDirectory() async {
    if (_cacheDir != null) return _cacheDir!;
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/$_cacheSubdir');
    if (!dir.existsSync()) {
      await dir.create(recursive: true);
    }
    _cacheDir = dir;
    return dir;
  }

  static Future<File> cacheFile(String videoCode) async {
    final dir = await cacheDirectory();
    return File('${dir.path}/$videoCode.mp4');
  }

  static Future<File> _partFile(String videoCode) async {
    final dir = await cacheDirectory();
    return File('${dir.path}/$videoCode.mp4.part');
  }

  /// يتحقق أن الملف MP4 حقيقي (ليس صفحة 404 HTML) دون حجب الخيط الرئيسي.
  static Future<bool> isValidFile(File file) async {
    if (!await file.exists()) return false;
    final len = await file.length();
    if (len < _minValidBytes) return false;
    RandomAccessFile? raf;
    try {
      raf = await file.open(mode: FileMode.read);
      final header = Uint8List(12);
      final read = await raf.readInto(header);
      if (read < 8) return false;
      // ....ftyp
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

  static Future<void> _deleteInvalid(File file) async {
    try {
      if (file.existsSync()) await file.delete();
    } catch (_) {}
  }

  static Future<bool> isCached(String videoCode) async {
    if (ExerciseCatalog.isBundledInApk(videoCode)) return true;
    final file = await cacheFile(videoCode);
    final ok = await isValidFile(file);
    if (ok) {
      _status[videoCode] = VideoLocalStatus.ready;
      _progress[videoCode] = 1;
    } else if (await file.exists()) {
      debugPrint('[ExerciseVideo] حذف ملف تالف: $videoCode.mp4');
      await _deleteInvalid(file);
    }
    return ok;
  }

  static Future<File> resolvePlayableFile(String videoCode) async {
    if (ExerciseCatalog.isBundledInApk(videoCode)) {
      final dest = await cacheFile(videoCode);
      final file = await _materializeBundledAsset(videoCode, dest);
      _status[videoCode] = VideoLocalStatus.ready;
      return file;
    }

    final cached = await cacheFile(videoCode);
    if (await isValidFile(cached)) {
      _status[videoCode] = VideoLocalStatus.ready;
      return cached;
    }
    await _deleteInvalid(cached);
    return ensureDownloaded(videoCode);
  }

  /// تنزيل فوري عبر HTTP (موثوق لشاشة التمرين) + يحدّث الحالة للواجهة.
  static Future<File> ensureDownloaded(String videoCode) async {
    if (ExerciseCatalog.isBundledInApk(videoCode)) {
      return resolvePlayableFile(videoCode);
    }

    final already = await cacheFile(videoCode);
    if (await isValidFile(already)) {
      _status[videoCode] = VideoLocalStatus.ready;
      _progress[videoCode] = 1;
      debugPrint('[ExerciseVideo] جاهز من الكاش: $videoCode.mp4');
      return already;
    }
    await _deleteInvalid(already);

    final existing = _waiters[videoCode];
    if (existing != null) return existing.future;

    final completer = Completer<File>();
    _waiters[videoCode] = completer;
    _status[videoCode] = VideoLocalStatus.downloading;
    _progress[videoCode] = 0;
    _emit(videoCode, force: true);

    () async {
      try {
        final sw = Stopwatch()..start();
        debugPrint('[ExerciseVideo] بدء تنزيل: $videoCode.mp4');
        final file = await _downloadViaHttp(videoCode);
        _status[videoCode] = VideoLocalStatus.ready;
        _progress[videoCode] = 1;
        final kb = ((await file.length()) / 1024).toStringAsFixed(1);
        debugPrint(
          '[ExerciseVideo] نجح التنزيل: $videoCode.mp4 ($kb KB) '
          'خلال ${sw.elapsedMilliseconds}ms',
        );
        if (!completer.isCompleted) completer.complete(file);
      } catch (e, st) {
        if (e is _DownloadPaused) {
          _status[videoCode] = VideoLocalStatus.missing;
          debugPrint('[ExerciseVideo] أُوقف $videoCode لإعطاء أولوية للتمرين المفتوح');
        } else {
          debugPrint('[ExerciseVideo] فشل التنزيل: $videoCode.mp4 — $e\n$st');
          unawaited(
            VideoPlaybackErrorLogger.log(
              videoCode: videoCode,
              stage: 'download',
              error: e,
              stackTrace: st,
              isBundled: false,
              player: 'http',
            ),
          );
          _status[videoCode] = VideoLocalStatus.failed;
        }
        if (!completer.isCompleted) completer.completeError(e, st);
      } finally {
        _waiters.remove(videoCode);
        _emit(videoCode, force: true);
      }
    }();

    return completer.future;
  }

  static Future<File> _downloadViaHttp(String videoCode) async {
    final dest = await cacheFile(videoCode);
    final part = await _partFile(videoCode);
    final urls = HostingerConfig.trainingVideoUrls(videoCode);
    Object? lastError;

    for (final url in urls) {
      try {
        return await _downloadUrlToCache(videoCode, url, part, dest);
      } catch (e) {
        if (e is _DownloadPaused) rethrow;
        lastError = e;
        debugPrint('[ExerciseVideo] رابط فشل $url: $e');
        try {
          if (part.existsSync()) await part.delete();
        } catch (_) {}
      }
    }
    throw StateError('تعذّر تنزيل $videoCode: $lastError');
  }

  static Future<File> _downloadUrlToCache(
    String videoCode,
    String url,
    File part,
    File dest,
  ) async {
    if (_foregroundCode != null && _foregroundCode != videoCode) {
      throw _DownloadPaused();
    }
    var existingLen = 0;
    if (part.existsSync()) {
      existingLen = part.lengthSync();
      // جزء تالف/صغير جداً — أعد من الصفر
      if (existingLen > 0 && existingLen < 512) {
        await _deleteInvalid(part);
        existingLen = 0;
      }
    }

    final request = http.Request('GET', Uri.parse(url));
    request.headers['Connection'] = 'keep-alive';
    if (existingLen > 0) {
      request.headers['Range'] = 'bytes=$existingLen-';
      debugPrint(
        '[ExerciseVideo] استئناف $videoCode من بايت $existingLen',
      );
    }

    final response = await _client.send(request).timeout(
      const Duration(seconds: 45),
    );

    final code = response.statusCode;
    final resumeOk = existingLen > 0 && code == 206;
    final fullOk = code == 200;
    if (!resumeOk && !fullOk) {
      if (existingLen > 0) {
        await _deleteInvalid(part);
      }
      throw StateError('HTTP $code');
    }

    // السيرفر تجاهل Range وأعاد الملف كاملاً
    final startAt = resumeOk ? existingLen : 0;
    if (!resumeOk && part.existsSync()) {
      await _deleteInvalid(part);
    }

    final totalHeader = response.headers['content-length'];
    final contentLen = int.tryParse(totalHeader ?? '');
    final total = resumeOk && contentLen != null
        ? startAt + contentLen
        : contentLen;

    if (_foregroundCode != null && _foregroundCode != videoCode) {
      throw _DownloadPaused();
    }
    final sink = part.openWrite(
      mode: resumeOk ? FileMode.append : FileMode.write,
    );
    var received = startAt;
    try {
      await for (final chunk in response.stream) {
        if (_foregroundCode != null && _foregroundCode != videoCode) {
          throw _DownloadPaused();
        }
        sink.add(chunk);
        received += chunk.length;
        if (total != null && total > 0) {
          _progress[videoCode] = (received / total).clamp(0.0, 0.99);
        }
        _status[videoCode] = VideoLocalStatus.downloading;
        _emit(videoCode);
      }
    } finally {
      await sink.flush();
      await sink.close();
    }

    if (!await isValidFile(part)) {
      await _deleteInvalid(part);
      throw StateError('الملف ليس MP4 صالحاً من $url');
    }
    if (dest.existsSync()) {
      await _deleteInvalid(dest);
    }
    await part.rename(dest.path);
    _progress[videoCode] = 1;
    debugPrint('[ExerciseVideo] حفظ: $videoCode.mp4 من $url');
    return dest;
  }

  static final Map<String, int> _lastEmitMs = {};

  static void _emit(String code, {bool force = false}) {
    if (_updates.isClosed) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    if (!force && code != _foregroundCode) {
      final last = _lastEmitMs[code] ?? 0;
      if (now - last < 250) return;
    } else if (!force) {
      final last = _lastEmitMs[code] ?? 0;
      if (now - last < 80) return;
    }
    _lastEmitMs[code] = now;
    _updates.add(code);
  }

  /// يوقف تنزيلات الخلفية ويعطي عرض المستخدم الأولوية، ثم يُستأنف الطابور.
  static Future<File> prioritizeDownload(String videoCode) async {
    await init();
    if (await isCached(videoCode)) {
      return resolvePlayableFile(videoCode);
    }
    _foregroundCode = videoCode;
    _queueRestartRequested = true;
    _status[videoCode] = VideoLocalStatus.downloading;
    _emit(videoCode, force: true);
    debugPrint('[ExerciseVideo] أولوية للتمرين المفتوح: $videoCode');
    try {
      return await ensureDownloaded(videoCode);
    } finally {
      if (_foregroundCode == videoCode) {
        _foregroundCode = null;
      }
      final position = _pendingPosition;
      final level = _pendingLevel;
      final day = _pendingDay;
      if (!_queueRunning && position != null && level != null && day != null) {
        unawaited(
          startBackgroundPrefetch(
            arabicPosition: position,
            levelKey: level,
            currentDay: day,
          ),
        );
      }
    }
  }

  static Future<void> startBackgroundPrefetch({
    required String arabicPosition,
    required String levelKey,
    required int currentDay,
  }) async {
    unawaited(init());

    _pendingPosition = arabicPosition;
    _pendingLevel = levelKey;
    _pendingDay = currentDay;
    if (_queueRunning) {
      _queueRestartRequested = true;
      return;
    }
    _queueRunning = true;
    try {
      do {
        _queueRestartRequested = false;
        while (_foregroundCode != null) {
          await Future<void>.delayed(const Duration(milliseconds: 150));
        }
        final position = _pendingPosition!;
        final level = _pendingLevel!;
        final day = _pendingDay!;
        final split = buildSplitQueues(
          arabicPosition: position,
          levelKey: level,
          currentDay: day,
        );

        final priorityPending = <String>[];
        var priorityReady = 0;
        for (final code in split.priority) {
          if (_queueRestartRequested) break;
          if (await isCached(code)) {
            priorityReady++;
            continue;
          }
          priorityPending.add(code);
        }

        final deferredPending = <String>[];
        var deferredReady = 0;
        for (final code in split.deferred) {
          if (_queueRestartRequested) break;
          if (await isCached(code)) {
            deferredReady++;
            continue;
          }
          deferredPending.add(code);
        }

        final totalReady = priorityReady + deferredReady;
        final totalPending = priorityPending.length + deferredPending.length;
        if (totalPending == 0) {
          debugPrint(
            '[ExerciseVideo] كل الفيديوهات جاهزة ($totalReady) — لا شيء للإكمال',
          );
        } else {
          debugPrint(
            '[ExerciseVideo] إكمال الباقي: جاهز=$totalReady ناقص=$totalPending '
            '(أولوية ${priorityPending.length} + باقي ${deferredPending.length})',
          );

          // 1) مهاجم + المركز الحالي أولاً (صامت) — الناقص فقط
          if (priorityPending.isNotEmpty) {
            debugPrint(
              '[ExerciseVideo] إكمال أولوية صامت: ${priorityPending.length} '
              '(مهاجم + $position) توازي $_maxConcurrentHttp',
            );
            await _downloadHttpBatch(priorityPending);
          }

          if (!_queueRestartRequested) {
            debugPrint('[ExerciseVideo] اكتملت أولوية المهاجم/المركز الحالي');
          }

          // 2) باقي المراكز بعد الأولوية — صامت أيضاً
          if (deferredPending.isNotEmpty && !_queueRestartRequested) {
            final still = <String>[];
            for (final code in deferredPending) {
              if (await isCached(code)) continue;
              if (_waiters.containsKey(code)) continue;
              still.add(code);
            }
            if (still.isEmpty) {
              debugPrint('[ExerciseVideo] باقي المراكز أصبحت جاهزة');
            } else {
              debugPrint(
                '[ExerciseVideo] إكمال باقي المراكز بصمت: ${still.length}',
              );
              await _downloadHttpBatch(still);
            }
          }
        }
      } while (_queueRestartRequested);
    } finally {
      _queueRunning = false;
    }
  }

  static Future<void> _downloadHttpBatch(List<String> codes) async {
    if (codes.isEmpty) return;
    var next = 0;
    Future<void> worker() async {
      while (!_queueRestartRequested) {
        while (_foregroundCode != null) {
          await Future<void>.delayed(const Duration(milliseconds: 150));
          if (_queueRestartRequested) return;
        }
        final i = next++;
        if (i >= codes.length) return;
        try {
          await ensureDownloaded(codes[i]);
        } catch (_) {}
      }
    }

    await Future.wait(
      List.generate(
        _maxConcurrentHttp.clamp(1, codes.length),
        (_) => worker(),
      ),
    );
  }

  /// أولوية (مهاجم + المركز الحالي) ثم باقي المراكز.
  static ({List<String> priority, List<String> deferred}) buildSplitQueues({
    required String arabicPosition,
    required String levelKey,
    required int currentDay,
  }) {
    final prioritySeen = <String>{};
    final priority = <String>[];
    final deferred = <String>[];

    void addPriority(String code) {
      if (ExerciseCatalog.isBundledInApk(code)) return;
      if (prioritySeen.add(code)) priority.add(code);
    }

    final positionKey = ExerciseCatalog.normalizePositionKey(arabicPosition);
    final forward = List<String>.from(ExerciseCatalog.forwardCodes);
    final current = List<String>.from(
      ExerciseCatalog.positionCodes(positionKey),
    );

    final todayFirst = <String>[];
    final day = currentDay.clamp(1, TrainingData.totalDays);
    for (final e in TrainingData.getDay(day, arabicPosition, levelKey)
        .exercises) {
      final code = AppLocalizations.videoCodeFromAsset(e.videoAsset);
      if (code != null && !ExerciseCatalog.isBundledInApk(code)) {
        todayFirst.add(code);
      }
    }

    if (positionKey == PositionKeys.forward) {
      for (final c in todayFirst) {
        addPriority(c);
      }
      for (final c in forward) {
        addPriority(c);
      }
    } else {
      final primary = <String>[
        ...todayFirst,
        ...current.where((c) => !todayFirst.contains(c)),
      ];
      final maxLen =
          primary.length > forward.length ? primary.length : forward.length;
      for (var i = 0; i < maxLen; i++) {
        if (i < forward.length) addPriority(forward[i]);
        if (i < primary.length) addPriority(primary[i]);
      }
    }

    for (final key in PositionKeys.all) {
      if (key == positionKey || key == PositionKeys.forward) continue;
      for (final code in ExerciseCatalog.positionCodes(key)) {
        if (ExerciseCatalog.isBundledInApk(code)) continue;
        if (prioritySeen.contains(code)) continue;
        deferred.add(code);
      }
    }

    return (priority: priority, deferred: deferred);
  }

  static List<String> buildPriorityQueue({
    required String arabicPosition,
    required String levelKey,
    required int currentDay,
  }) {
    final split = buildSplitQueues(
      arabicPosition: arabicPosition,
      levelKey: levelKey,
      currentDay: currentDay,
    );
    return [...split.priority, ...split.deferred];
  }

  /// تنزيل صامت فوري — يُستدعى عند فتح صفحة اختبار التقييم.
  static void prefetchCodes(Iterable<String> codes) {
    final unique = <String>[];
    final seen = <String>{};
    for (final code in codes) {
      if (code.isEmpty) continue;
      if (ExerciseCatalog.isBundledInApk(code)) continue;
      if (!seen.add(code)) continue;
      unique.add(code);
    }
    if (unique.isEmpty) return;
    unawaited(() async {
      await init();
      debugPrint(
        '[ExerciseVideo] تنزيل صامت لاختبار التقييم: ${unique.join(',')}',
      );
      await _downloadHttpBatch(unique);
    }());
  }

  static Future<File> _materializeBundledAsset(
    String videoCode,
    File dest,
  ) async {
    final assetPath = ExerciseCatalog.videoPath(videoCode);
    final byteData = await rootBundle.load(assetPath);
    final expectedLen = byteData.lengthInBytes;

    if (await dest.exists() &&
        await dest.length() == expectedLen &&
        await isValidFile(dest)) {
      return dest;
    }

    await _deleteInvalid(dest);
    await dest.writeAsBytes(
      byteData.buffer.asUint8List(
        byteData.offsetInBytes,
        expectedLen,
      ),
      flush: true,
    );
    if (!await isValidFile(dest)) {
      throw StateError('أصل الإحماء تالف أو غير موجود: $assetPath');
    }
    return dest;
  }
}
