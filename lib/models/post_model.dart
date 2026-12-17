import '../l10n/app_localizations.dart';

class PostModel {
  final String id;
  final String? authorUid;
  final String? authorUsername;
  final String? authorPhotoUrl;
  final String? guestName;
  final String? guestRank;
  final String? guestDeviceId;
  final String content;
  final String? mediaUrl;
  final String mediaType;
  final bool isPublished;
  final bool isUnderReview;
  final bool isDeleted;
  final bool flaggedByCopyright;
  final bool? authorIsGuest;
  final String category;
  final int likesCount;
  final int commentsCount;
  final DateTime createdAt;

  const PostModel({
    required this.id,
    this.authorUid,
    this.authorUsername,
    this.authorPhotoUrl,
    this.guestName,
    this.guestRank,
    this.guestDeviceId,
    required this.content,
    this.mediaUrl,
    this.mediaType = 'text',
    this.isPublished = true,
    this.isUnderReview = false,
    this.isDeleted = false,
    this.flaggedByCopyright = false,
    this.authorIsGuest,
    this.category = 'post',
    this.likesCount = 0,
    this.commentsCount = 0,
    required this.createdAt,
  });

  String displayNameFor(AppLocalizations l10n) {
    final name = authorUid != null
        ? (authorUsername ?? guestName)
        : guestName;
    if (name == null || name.isEmpty) return l10n.guestDefaultName;
    return name;
  }

  String get displayName => authorUid != null
      ? (authorUsername ?? guestName ?? '')
      : (guestName ?? '');

  String get displayRank => guestRank ?? '';

  bool get isGuest =>
      authorIsGuest == true ||
      (authorUid == null && guestName != null);

  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      id: json['id'] as String,
      authorUid: json['authorUid'] as String?,
      authorUsername: json['authorUsername'] as String?,
      authorPhotoUrl: json['authorPhotoUrl'] as String?,
      guestName: json['guestName'] as String?,
      guestRank: json['guestRank'] as String?,
      guestDeviceId: json['guestDeviceId'] as String?,
      content: json['content'] as String? ?? '',
      mediaUrl: json['mediaUrl'] as String?,
      mediaType: json['mediaType'] as String? ?? 'text',
      isPublished: json['isPublished'] as bool? ?? true,
      isUnderReview: json['isUnderReview'] as bool? ?? false,
      isDeleted: json['isDeleted'] as bool? ?? false,
      flaggedByCopyright: json['flaggedByCopyright'] as bool? ?? false,
      authorIsGuest: json['authorIsGuest'] as bool?,
      category: json['category'] as String? ?? 'post',
      likesCount: json['likesCount'] as int? ?? 0,
      commentsCount: json['commentsCount'] as int? ?? 0,
      createdAt: _parseDate(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'authorUid': authorUid,
        'authorUsername': authorUsername,
        'authorPhotoUrl': authorPhotoUrl,
        'guestName': guestName,
        'guestRank': guestRank,
        'guestDeviceId': guestDeviceId,
        'content': content,
        'mediaUrl': mediaUrl,
        'mediaType': mediaType,
        'isPublished': isPublished,
        'isUnderReview': isUnderReview,
        'isDeleted': isDeleted,
        'flaggedByCopyright': flaggedByCopyright,
        'authorIsGuest': authorIsGuest,
        'category': category,
        'likesCount': likesCount,
        'commentsCount': commentsCount,
        'createdAt': createdAt.toIso8601String(),
      };

  PostModel copyWith({
    String? id,
    String? authorUid,
    String? authorUsername,
    String? authorPhotoUrl,
    String? guestName,
    String? guestRank,
    String? guestDeviceId,
    String? content,
    String? mediaUrl,
    String? mediaType,
    bool? isPublished,
    bool? isUnderReview,
    bool? isDeleted,
    bool? flaggedByCopyright,
    bool? authorIsGuest,
    String? category,
    int? likesCount,
    int? commentsCount,
    DateTime? createdAt,
  }) {
    return PostModel(
      id: id ?? this.id,
      authorUid: authorUid ?? this.authorUid,
      authorUsername: authorUsername ?? this.authorUsername,
      authorPhotoUrl: authorPhotoUrl ?? this.authorPhotoUrl,
      guestName: guestName ?? this.guestName,
      guestRank: guestRank ?? this.guestRank,
      guestDeviceId: guestDeviceId ?? this.guestDeviceId,
      content: content ?? this.content,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      mediaType: mediaType ?? this.mediaType,
      isPublished: isPublished ?? this.isPublished,
      isUnderReview: isUnderReview ?? this.isUnderReview,
      isDeleted: isDeleted ?? this.isDeleted,
      flaggedByCopyright: flaggedByCopyright ?? this.flaggedByCopyright,
      authorIsGuest: authorIsGuest ?? this.authorIsGuest,
      category: category ?? this.category,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  static DateTime _parseDate(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }
}
