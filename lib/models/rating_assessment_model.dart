class RatingAssessment {
  final String id;
  final String uid;
  final String displayName;
  final String username;
  final String position;
  final String? photoUrl;
  final String status;
  final String weekCode;
  final DateTime submittedAt;
  final Map<String, int> scores;
  final int? overall;
  final String? adminPhotoUrl;
  final String? cardImageUrl;
  final String? postId;
  final DateTime? reviewedAt;
  final DateTime? publishedAt;

  const RatingAssessment({
    required this.id,
    required this.uid,
    required this.displayName,
    required this.username,
    required this.position,
    this.photoUrl,
    required this.status,
    required this.weekCode,
    required this.submittedAt,
    this.scores = const {},
    this.overall,
    this.adminPhotoUrl,
    this.cardImageUrl,
    this.postId,
    this.reviewedAt,
    this.publishedAt,
  });

  static const submitted = 'submitted';
  static const pendingReview = 'pendingReview';
  static const published = 'published';
  static const rejected = 'rejected';

  bool get isOpen => status == submitted || status == pendingReview;
  bool get isPublished => status == published;
  String? get cardPhotoUrl {
    final card = cardImageUrl?.trim();
    if (card != null && card.isNotEmpty) return card;
    final admin = adminPhotoUrl?.trim();
    if (admin != null && admin.isNotEmpty) return admin;
    return null;
  }

  factory RatingAssessment.fromJson(Map<String, dynamic> json) {
    final rawScores = json['scores'];
    final scores = <String, int>{};
    if (rawScores is Map) {
      for (final e in rawScores.entries) {
        scores['${e.key}'] = (e.value as num?)?.toInt() ?? 0;
      }
    }
    return RatingAssessment(
      id: json['id'] as String? ?? '',
      uid: json['uid'] as String? ?? '',
      displayName: json['displayName'] as String? ?? '',
      username: json['username'] as String? ?? '',
      position: json['position'] as String? ?? '',
      photoUrl: json['photoUrl'] as String?,
      status: json['status'] as String? ?? submitted,
      weekCode: json['weekCode'] as String? ?? '',
      submittedAt: _parseDate(json['submittedAt']),
      scores: scores,
      overall: (json['overall'] as num?)?.toInt(),
      adminPhotoUrl: json['adminPhotoUrl'] as String?,
      cardImageUrl: json['cardImageUrl'] as String?,
      postId: json['postId'] as String?,
      reviewedAt: json['reviewedAt'] == null ? null : _parseDate(json['reviewedAt']),
      publishedAt:
          json['publishedAt'] == null ? null : _parseDate(json['publishedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{
      'id': id,
      'uid': uid,
      'displayName': displayName,
      'username': username,
      'position': position,
      'status': status,
      'weekCode': weekCode,
      'submittedAt': submittedAt.toIso8601String(),
      'scores': scores,
    };
    if (photoUrl != null) data['photoUrl'] = photoUrl;
    if (overall != null) data['overall'] = overall;
    if (adminPhotoUrl != null) data['adminPhotoUrl'] = adminPhotoUrl;
    if (cardImageUrl != null) data['cardImageUrl'] = cardImageUrl;
    if (postId != null) data['postId'] = postId;
    if (reviewedAt != null) data['reviewedAt'] = reviewedAt!.toIso8601String();
    if (publishedAt != null) {
      data['publishedAt'] = publishedAt!.toIso8601String();
    }
    return data;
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
