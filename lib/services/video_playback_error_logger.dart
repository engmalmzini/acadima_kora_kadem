import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// يسجّل مشاكل تشغيل/تنزيل فيديوهات التمرين فقط في Firestore
/// المجموعة: `video_playback_errors` (قراءة للأدمن).
class VideoPlaybackErrorLogger {
  static const _collection = 'video_playback_errors';
  static const _dedupeWindow = Duration(minutes: 5);
  static const _maxReason = 1800;
  static const _maxStack = 2500;

  static final Map<String, DateTime> _recentKeys = {};

  /// [stage] أمثلة: download | resolve | play_native | play_flutter | asset | invalid_file
  static Future<void> log({
    required String videoCode,
    required String stage,
    required Object error,
    StackTrace? stackTrace,
    String? filePath,
    int? fileBytes,
    String? player,
    bool? isBundled,
    Map<String, Object?>? extra,
  }) async {
    final reason = _truncate(error.toString(), _maxReason);
    final dedupeKey = '$videoCode|$stage|${reason.hashCode}';
    final now = DateTime.now();
    final last = _recentKeys[dedupeKey];
    if (last != null && now.difference(last) < _dedupeWindow) {
      return;
    }
    _recentKeys[dedupeKey] = now;
    _pruneOld(now);

    try {
      final user = FirebaseAuth.instance.currentUser;
      final payload = <String, Object?>{
        'videoCode': videoCode,
        'stage': stage,
        'reason': reason,
        'player': player,
        'isBundled': isBundled,
        'filePath': filePath,
        'fileBytes': fileBytes,
        'platform': defaultTargetPlatform.name,
        'os': Platform.operatingSystem,
        'osVersion': Platform.operatingSystemVersion,
        'uid': user?.uid,
        'isAnonymous': user?.isAnonymous,
        'appVersion': '1.0.6+8',
        'clientAt': now.toUtc().toIso8601String(),
        'createdAt': FieldValue.serverTimestamp(),
        if (stackTrace != null)
          'stackTrace': _truncate(stackTrace.toString(), _maxStack),
        if (extra != null && extra.isNotEmpty) 'extra': extra,
      }..removeWhere((_, v) => v == null);

      await FirebaseFirestore.instance.collection(_collection).add(payload);
      debugPrint(
        '[VideoErrorLog] سُجّل: $videoCode stage=$stage — $reason',
      );
    } catch (e) {
      // لا نكسر تجربة المستخدم لو فشل التسجيل
      debugPrint('[VideoErrorLog] تعذّر التسجيل: $e');
    }
  }

  static String _truncate(String value, int max) {
    if (value.length <= max) return value;
    return '${value.substring(0, max)}…';
  }

  static void _pruneOld(DateTime now) {
    if (_recentKeys.length < 80) return;
    _recentKeys.removeWhere(
      (_, t) => now.difference(t) > _dedupeWindow,
    );
  }
}
