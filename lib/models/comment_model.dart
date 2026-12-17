import '../l10n/app_localizations.dart';

class CommentModel {
  final String id;
  final String postId;
  final String? authorUid;
  final String? authorUsername;
  final String? guestName;
  final String? guestRank;
  final String? parentCommentId;
  final String? replyToName;
  final String content;
  final int likesCount;
  final bool authorIsGuest;
  final DateTime createdAt;

  const CommentModel({
    required this.id,
    required this.postId,
    this.authorUid,
    this.authorUsername,
    this.guestName,
    this.guestRank,
    this.parentCommentId,
    this.replyToName,
    required this.content,
    this.likesCount = 0,
    this.authorIsGuest = false,
    required this.createdAt,
  });

  bool get isReply => parentCommentId != null && parentCommentId!.isNotEmpty;

  /// ضيف محلي قديم (بدون uid) أو ضيف Firebase.
  bool get showGuestBadge =>
      authorUid == null || authorUid!.isEmpty || authorIsGuest;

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

  CommentModel copyWith({
    String? id,
    String? postId,
    String? authorUid,
    String? authorUsername,
    String? guestName,
    String? guestRank,
    String? parentCommentId,
    String? replyToName,
    String? content,
    int? likesCount,
    bool? authorIsGuest,
    DateTime? createdAt,
  }) {
    return CommentModel(
      id: id ?? this.id,
      postId: postId ?? this.postId,
      authorUid: authorUid ?? this.authorUid,
      authorUsername: authorUsername ?? this.authorUsername,
      guestName: guestName ?? this.guestName,
      guestRank: guestRank ?? this.guestRank,
      parentCommentId: parentCommentId ?? this.parentCommentId,
      replyToName: replyToName ?? this.replyToName,
      content: content ?? this.content,
      likesCount: likesCount ?? this.likesCount,
      authorIsGuest: authorIsGuest ?? this.authorIsGuest,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory CommentModel.fromJson(Map<String, dynamic> json) {
    return CommentModel(
      id: json['id'] as String,
      postId: json['postId'] as String,
      authorUid: json['authorUid'] as String?,
      authorUsername: json['authorUsername'] as String?,
      guestName: json['guestName'] as String?,
      guestRank: json['guestRank'] as String?,
      parentCommentId: json['parentCommentId'] as String?,
      replyToName: json['replyToName'] as String?,
      content: json['content'] as String? ?? '',
      likesCount: (json['likesCount'] as num?)?.toInt() ?? 0,
      authorIsGuest: json['authorIsGuest'] as bool? ?? false,
      createdAt: _parseDate(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'postId': postId,
        'authorUid': authorUid,
        'authorUsername': authorUsername,
        'guestName': guestName,
        'guestRank': guestRank,
        if (parentCommentId != null) 'parentCommentId': parentCommentId,
        if (replyToName != null) 'replyToName': replyToName,
        'content': content,
        'likesCount': likesCount,
        'authorIsGuest': authorIsGuest,
        'createdAt': createdAt.toIso8601String(),
      };

  static DateTime _parseDate(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }
}

class CommentThread {
  final CommentModel parent;
  final List<CommentModel> replies;

  const CommentThread({required this.parent, required this.replies});

  int get replyCount => replies.length;
}

/// ترتيب التعليقات: رئيسية ثم ردودها (قائمة مسطّحة).
List<CommentModel> organizeComments(List<CommentModel> raw) {
  return groupCommentThreads(raw)
      .expand((t) => [t.parent, ...t.replies])
      .toList();
}

/// خيوط تعليقات جاهزة للعرض بأسلوب يوتيوب.
/// الرد على رد يُجمَّع تحت التعليق الرئيسي مع @اسم.
List<CommentThread> groupCommentThreads(List<CommentModel> raw) {
  final filtered = raw.where((c) => c.content.trim().isNotEmpty).toList();
  final byId = {for (final c in filtered) c.id: c};

  String rootParentId(CommentModel reply) {
    var pid = reply.parentCommentId!;
    var guard = 0;
    while (guard++ < 32) {
      final parent = byId[pid];
      if (parent == null || !parent.isReply) return pid;
      pid = parent.parentCommentId!;
    }
    return reply.parentCommentId!;
  }

  final topLevel = filtered.where((c) => !c.isReply).toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  final repliesByParent = <String, List<CommentModel>>{};
  for (final c in filtered.where((c) => c.isReply)) {
    final parentId = rootParentId(c);
    repliesByParent.putIfAbsent(parentId, () => []).add(c);
  }
  for (final list in repliesByParent.values) {
    list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  return [
    for (final parent in topLevel)
      CommentThread(
        parent: parent,
        replies: repliesByParent[parent.id] ?? const [],
      ),
  ];
}

int countTopLevelComments(List<CommentModel> raw) {
  return raw
      .where((c) => c.content.trim().isNotEmpty && !c.isReply)
      .length;
}
