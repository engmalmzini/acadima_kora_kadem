import 'dart:io';

import 'hostinger_upload_service.dart';
import 'media_compression_service.dart';

class StorageService {
  final HostingerUploadService _hostinger = HostingerUploadService();

  /// صور الملف الشخصي تُرفع على Hostinger مثل وسائط المنشورات.
  Future<String> uploadProfilePhoto(String uid, File image) async {
    final compressed =
        await MediaCompressionService.compressImageForUpload(image);
    return _hostinger.uploadProfilePhoto(uid, compressed);
  }

  /// صور وفيديوهات المنشورات تُرفع على Hostinger.
  Future<String> uploadPostMedia(
    String postId,
    File media,
    String type, {
    void Function(double progress)? onProgress,
  }) {
    return _hostinger.uploadPostMedia(
      postId,
      media,
      type,
      onProgress: onProgress,
    );
  }
}
