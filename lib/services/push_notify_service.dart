import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../core/constants/hostinger_config.dart';
import '../l10n/app_localizations.dart';
import '../providers/locale_provider.dart';
import 'firestore_service.dart';

enum PushNotifyType {
  follow,
  likePost,
  likeComment,
  comment,
  reply,
  newPost,
  ratingCardReady,
}

/// يرسل إشعارات التفاعل عبر Hostinger → FCM Topic `user_{uid}`
/// والنص يُبنى بلغة المستلم (preferredLanguage).
class PushNotifyService {
  PushNotifyService({FirestoreService? firestore})
      : _firestore = firestore ?? FirestoreService();

  final FirestoreService _firestore;

  Future<void> notifyUser({
    required String targetUid,
    required String actorName,
    required PushNotifyType type,
    String? route,
    Map<String, String>? extraData,
  }) async {
    final target = targetUid.trim();
    if (target.isEmpty) return;

    try {
      final user = await _firestore.getUser(target);
      final lang = _normalizeLang(user?.preferredLanguage);
      final l10n = AppLocalizations.forLanguage(lang);
      final name =
          actorName.trim().isEmpty ? l10n.guestDefaultName : actorName.trim();

      late final String title;
      late final String body;
      switch (type) {
        case PushNotifyType.follow:
          title = l10n.pushJoinedCircleTitle;
          body = l10n.pushJoinedCircleBody(name);
          break;
        case PushNotifyType.likePost:
          title = l10n.pushLikedPostTitle;
          body = l10n.pushLikedPostBody(name);
          break;
        case PushNotifyType.likeComment:
          title = l10n.pushLikedCommentTitle;
          body = l10n.pushLikedCommentBody(name);
          break;
        case PushNotifyType.comment:
          title = l10n.pushCommentedTitle;
          body = l10n.pushCommentedBody(name);
          break;
        case PushNotifyType.reply:
          title = l10n.pushRepliedTitle;
          body = l10n.pushRepliedBody(name);
          break;
        case PushNotifyType.newPost:
          title = l10n.pushNewPostTitle;
          body = l10n.pushNewPostBody(name);
          break;
        case PushNotifyType.ratingCardReady:
          title = l10n.pushRatingCardTitle;
          body = l10n.pushRatingCardBody;
          break;
      }

      final data = <String, String>{
        'type': type.name,
        if (route != null && route.isNotEmpty) 'route': route,
        ...?extraData,
      };

      final response = await http
          .post(
            Uri.parse(HostingerConfig.notifyPushEndpoint),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'api_key': HostingerConfig.uploadApiKey,
              'targetUid': target,
              'title': title,
              'body': body,
              'data': data,
            }),
          )
          .timeout(const Duration(seconds: 12));

      if (response.statusCode >= 300) {
        debugPrint(
          'Push notify failed (${response.statusCode}): ${response.body}',
        );
      } else {
        debugPrint(
          'Push notify ok → $target type=${type.name} '
          '(${response.statusCode}) ${response.body}',
        );
      }
    } catch (e, st) {
      debugPrint('Push notify error: $e\n$st');
    }
  }

  /// إشعار كل متابعي الناشر عند نشر منشور جديد.
  Future<void> notifyFollowersOfNewPost({
    required String authorUid,
    required String actorName,
    required String postId,
  }) async {
    final author = authorUid.trim();
    if (author.isEmpty || postId.trim().isEmpty) return;

    try {
      final followerUids = await _firestore.listFollowerUids(author);
      if (followerUids.isEmpty) return;

      const chunkSize = 8;
      for (var i = 0; i < followerUids.length; i += chunkSize) {
        final end = (i + chunkSize < followerUids.length)
            ? i + chunkSize
            : followerUids.length;
        final chunk = followerUids.sublist(i, end);
        await Future.wait(
          chunk.map(
            (uid) => notifyUser(
              targetUid: uid,
              actorName: actorName,
              type: PushNotifyType.newPost,
              route: '/post/$postId',
            ),
          ),
        );
      }
    } catch (e, st) {
      debugPrint('Notify followers of new post failed: $e\n$st');
    }
  }

  String _normalizeLang(String? code) {
    final c = (code ?? 'ar').toLowerCase().trim();
    if (LocaleNotifier.supportedCodes.contains(c)) return c;
    return 'ar';
  }
}
