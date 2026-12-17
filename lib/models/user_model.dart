import '../core/constants/position_keys.dart';

class UserModel {
  final String uid;
  final String email;
  final String username;
  final String displayName;
  final String? photoUrl;
  final String? ratingCardUrl;
  final String position;
  final String rank;
  final int rankPoints;
  final bool isAdmin;
  final bool isSuspended;
  final bool isGuest;
  final String? guestDeviceId;
  final bool? linkGuestPosts;
  final int followersCount;
  final int followingCount;
  final String? preferredLanguage;
  final DateTime createdAt;
  final DateTime? lastRatingTestAt;
  final String? latestRatingStatus;
  final String? latestRatingAssessmentId;
  final int? ratingOverall;
  final Map<String, int> ratingScores;

  const UserModel({
    required this.uid,
    required this.email,
    required this.username,
    required this.displayName,
    this.photoUrl,
    this.ratingCardUrl,
    required this.position,
    required this.rank,
    required this.rankPoints,
    this.isAdmin = false,
    this.isSuspended = false,
    this.isGuest = false,
    this.guestDeviceId,
    this.linkGuestPosts,
    this.followersCount = 0,
    this.followingCount = 0,
    this.preferredLanguage,
    required this.createdAt,
    this.lastRatingTestAt,
    this.latestRatingStatus,
    this.latestRatingAssessmentId,
    this.ratingOverall,
    this.ratingScores = const {},
  });

  bool get hasProfilePhoto {
    final url = photoUrl?.trim();
    return url != null && url.isNotEmpty;
  }

  bool get hasRatingCard {
    final url = ratingCardUrl?.trim();
    return url != null && url.isNotEmpty;
  }

  bool get hasSkillRatings =>
      ratingOverall != null || ratingScores.isNotEmpty;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid'] as String? ?? '',
      email: json['email'] as String? ?? '',
      username: json['username'] as String? ?? 'player',
      displayName: json['displayName'] as String? ?? '',
      photoUrl: json['photoUrl'] as String?,
      ratingCardUrl: json['ratingCardUrl'] as String?,
      position: PositionKeys.normalize(json['position'] as String?),
      rank: json['rank'] as String? ?? '',
      rankPoints: (json['rankPoints'] as num?)?.toInt() ?? 0,
      isAdmin: json['isAdmin'] as bool? ?? false,
      isSuspended: json['isSuspended'] as bool? ?? false,
      isGuest: json['isGuest'] as bool? ?? false,
      guestDeviceId: json['guestDeviceId'] as String?,
      linkGuestPosts: json['linkGuestPosts'] as bool?,
      followersCount: (json['followersCount'] as num?)?.toInt() ?? 0,
      followingCount: (json['followingCount'] as num?)?.toInt() ?? 0,
      preferredLanguage: json['preferredLanguage'] as String?,
      createdAt: _parseDate(json['createdAt']),
      lastRatingTestAt: json['lastRatingTestAt'] == null
          ? null
          : _parseDate(json['lastRatingTestAt']),
      latestRatingStatus: json['latestRatingStatus'] as String?,
      latestRatingAssessmentId: json['latestRatingAssessmentId'] as String?,
      ratingOverall: (json['ratingOverall'] as num?)?.toInt(),
      ratingScores: _parseScores(json['ratingScores']),
    );
  }

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'email': email,
        'username': username,
        'displayName': displayName,
        'photoUrl': photoUrl,
        'ratingCardUrl': ratingCardUrl,
        'position': position,
        'rank': rank,
        'rankPoints': rankPoints,
        'isAdmin': isAdmin,
        'isSuspended': isSuspended,
        'isGuest': isGuest,
        'guestDeviceId': guestDeviceId,
        'linkGuestPosts': linkGuestPosts,
        'followersCount': followersCount,
        'followingCount': followingCount,
        if (preferredLanguage != null) 'preferredLanguage': preferredLanguage,
        'createdAt': createdAt.toIso8601String(),
        if (lastRatingTestAt != null)
          'lastRatingTestAt': lastRatingTestAt!.toIso8601String(),
        if (latestRatingStatus != null)
          'latestRatingStatus': latestRatingStatus,
        if (latestRatingAssessmentId != null)
          'latestRatingAssessmentId': latestRatingAssessmentId,
        if (ratingOverall != null) 'ratingOverall': ratingOverall,
        if (ratingScores.isNotEmpty) 'ratingScores': ratingScores,
      };

  UserModel copyWith({
    String? uid,
    String? email,
    String? username,
    String? displayName,
    String? photoUrl,
    String? ratingCardUrl,
    String? position,
    String? rank,
    int? rankPoints,
    bool? isAdmin,
    bool? isSuspended,
    bool? isGuest,
    String? guestDeviceId,
    bool? linkGuestPosts,
    int? followersCount,
    int? followingCount,
    String? preferredLanguage,
    DateTime? createdAt,
    DateTime? lastRatingTestAt,
    String? latestRatingStatus,
    String? latestRatingAssessmentId,
    int? ratingOverall,
    Map<String, int>? ratingScores,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      ratingCardUrl: ratingCardUrl ?? this.ratingCardUrl,
      position: position ?? this.position,
      rank: rank ?? this.rank,
      rankPoints: rankPoints ?? this.rankPoints,
      isAdmin: isAdmin ?? this.isAdmin,
      isSuspended: isSuspended ?? this.isSuspended,
      isGuest: isGuest ?? this.isGuest,
      guestDeviceId: guestDeviceId ?? this.guestDeviceId,
      linkGuestPosts: linkGuestPosts ?? this.linkGuestPosts,
      followersCount: followersCount ?? this.followersCount,
      followingCount: followingCount ?? this.followingCount,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      createdAt: createdAt ?? this.createdAt,
      lastRatingTestAt: lastRatingTestAt ?? this.lastRatingTestAt,
      latestRatingStatus: latestRatingStatus ?? this.latestRatingStatus,
      latestRatingAssessmentId:
          latestRatingAssessmentId ?? this.latestRatingAssessmentId,
      ratingOverall: ratingOverall ?? this.ratingOverall,
      ratingScores: ratingScores ?? this.ratingScores,
    );
  }

  static Map<String, int> _parseScores(dynamic raw) {
    final scores = <String, int>{};
    if (raw is Map) {
      for (final e in raw.entries) {
        scores['${e.key}'] = (e.value as num?)?.toInt() ?? 0;
      }
    }
    return scores;
  }

  static DateTime _parseDate(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    try {
      final seconds = (value as dynamic).seconds as int?;
      if (seconds != null) {
        return DateTime.fromMillisecondsSinceEpoch(seconds * 1000);
      }
    } catch (_) {}
    return DateTime.now();
  }
}
