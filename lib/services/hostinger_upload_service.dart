import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../core/constants/hostinger_config.dart';
import '../l10n/app_localizations.dart';

class HostingerUploadException implements Exception {
  final String message;
  HostingerUploadException(this.message);

  @override
  String toString() => message;
}

class HostingerUploadService {
  static const uploadTimeout = Duration(seconds: 45);

  Future<String> uploadPostMedia(
    String postId,
    File media,
    String type, {
    void Function(double progress)? onProgress,
  }) {
    return _uploadToFolder(
      folder: 'posts',
      fileId: postId,
      media: media,
      type: type,
      onProgress: onProgress,
    );
  }

  Future<String> uploadProfilePhoto(
    String uid,
    File image, {
    void Function(double progress)? onProgress,
  }) {
    // نفس مجلد وآلية رفع وسائط المنشورات (مجلد profiles قد لا يكون مفعّلاً على السيرفر).
    return uploadPostMedia(
      'profile_$uid',
      image,
      'image',
      onProgress: onProgress,
    );
  }

  Future<String> _uploadToFolder({
    required String folder,
    required String fileId,
    required File media,
    required String type,
    void Function(double progress)? onProgress,
  }) async {
    _assertConfigured();

    final extension = _resolveExtension(media, type);
    final fileName = '$fileId.$extension';

    final request = http.MultipartRequest(
      'POST',
      Uri.parse(HostingerConfig.uploadEndpoint),
    )
      ..headers['X-Academia-Api-Key'] = HostingerConfig.uploadApiKey
      ..fields['api_key'] = HostingerConfig.uploadApiKey
      ..fields['folder'] = folder
      ..fields['file_id'] = fileId
      ..files.add(
        await http.MultipartFile.fromPath(
          'file',
          media.path,
          filename: fileName,
        ),
      );

    onProgress?.call(0.01);

    final response = await _sendWithProgress(request, onProgress).timeout(
      uploadTimeout,
      onTimeout: () => throw HostingerUploadException(
        AppLocalizations.current.uploadTimeoutError,
      ),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final serverMessage = _extractServerMessage(response.body);
      if (response.statusCode == 401) {
        throw HostingerUploadException(
          AppLocalizations.current.uploadAuthFailed(serverMessage),
        );
      }
      throw HostingerUploadException(
        AppLocalizations.current.uploadHttpFailed(
          response.statusCode,
          serverMessage,
        ),
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw HostingerUploadException(
        AppLocalizations.current.uploadInvalidResponse,
      );
    }

    if (decoded['success'] != true) {
      final message =
          decoded['message']?.toString() ?? AppLocalizations.current.uploadFileFailed;
      throw HostingerUploadException(message);
    }

    final url = decoded['url']?.toString();
    if (url == null || url.isEmpty) {
      throw HostingerUploadException(AppLocalizations.current.uploadNoUrl);
    }

    onProgress?.call(1.0);
    return url;
  }

  Future<http.Response> _sendWithProgress(
    http.MultipartRequest request,
    void Function(double progress)? onProgress,
  ) async {
    final client = http.Client();
    try {
      // finalize() يضبط Content-Type مع boundary — يجب أن يحدث قبل نسخ headers.
      final bodyStream = request.finalize();
      final totalBytes = request.contentLength;
      var sentBytes = 0;

      final streamedRequest = http.StreamedRequest('POST', request.url)
        ..headers.addAll(request.headers)
        ..contentLength = totalBytes;

      // يجب بدء الطلب قبل كتابة البيانات لتجنب التعليق (deadlock).
      final responseFuture = client.send(streamedRequest);

      await for (final chunk in bodyStream) {
        sentBytes += chunk.length;
        if (totalBytes > 0) {
          onProgress?.call((sentBytes / totalBytes).clamp(0.0, 1.0));
        }
        streamedRequest.sink.add(chunk);
      }
      await streamedRequest.sink.close();

      return await http.Response.fromStream(await responseFuture);
    } catch (e) {
      if (e is HostingerUploadException) rethrow;
      throw HostingerUploadException(
        AppLocalizations.current.uploadConnectionFailed('$e'),
      );
    } finally {
      client.close();
    }
  }

  void _assertConfigured() {
    if (HostingerConfig.uploadEndpoint.contains('YOUR-DOMAIN')) {
      throw HostingerUploadException(
        AppLocalizations.current.uploadConfigEndpoint,
      );
    }
    if (HostingerConfig.uploadApiKey == 'CHANGE_THIS_SECRET_KEY') {
      throw HostingerUploadException(
        AppLocalizations.current.uploadConfigApiKey,
      );
    }
  }

  String _resolveExtension(File media, String type) {
    if (type == 'video') {
      // فرض mp4 لتوافق VideoView على كل الأجهزة
      return 'mp4';
    }
    final ext = media.path.split('.').last.toLowerCase();
    const imageExts = {'jpg', 'jpeg', 'png', 'webp', 'gif', 'heic'};

    if (imageExts.contains(ext)) {
      return ext == 'jpeg' ? 'jpg' : ext;
    }
    return 'jpg';
  }

  String _extractServerMessage(String rawBody) {
    try {
      final decoded = jsonDecode(rawBody);
      if (decoded is Map<String, dynamic>) {
        final message = decoded['message']?.toString().trim();
        if (message != null && message.isNotEmpty) return message;
      }
    } catch (_) {
      // Keep original body when it is not JSON.
    }
    return rawBody;
  }
}
