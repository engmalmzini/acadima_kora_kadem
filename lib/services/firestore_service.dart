import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../core/utils/helpers.dart';
import '../core/utils/validators.dart';
import '../l10n/app_localizations.dart';
import '../models/admin_queue_model.dart';
import '../models/app_config_model.dart';
import '../models/comment_model.dart';
import '../models/post_model.dart';
import '../models/rating_assessment_model.dart';
import '../core/constants/position_keys.dart';
import '../core/constants/training_levels.dart';
import '../models/day_progress_model.dart';
import '../models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> createUser(UserModel user) async {
    await _db.collection('users').doc(user.uid).set(user.toJson());
  }

  Future<UserModel?> getUser(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromJson(doc.data()!);
  }

  /// يتابع مستند المستخدم ليُحدَّث الواجهة فور إنشاء الملف بعد تسجيل جوجل.
  Stream<UserModel?> watchUser(String uid) {
    return _db.collection('users').doc(uid).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return UserModel.fromJson(doc.data()!);
    });
  }

  Future<UserModel?> getUserByUsername(String username) async {
    final snapshot = await _db
        .collection('users')
        .where('username', isEqualTo: username.toLowerCase())
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return null;
    return UserModel.fromJson(snapshot.docs.first.data());
  }

  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    await _db.collection('users').doc(uid).update(data);
  }

  Future<void> mergeUserFields(String uid, Map<String, dynamic> data) async {
    await _db.collection('users').doc(uid).set(data, SetOptions(merge: true));
  }

  Future<void> addRankPoints(String uid, int points) async {
    final user = await getUser(uid);
    if (user == null) return;
    final newPoints = user.rankPoints + points;
    final newRank = Helpers.calculateRank(newPoints, AppLocalizations.current);
    await updateUser(uid, {
      'rankPoints': newPoints,
      'rank': newRank,
    });
  }

  Stream<List<PostModel>> getCommunityPosts() {
    return _db
        .collection('posts')
        .where('isPublished', isEqualTo: true)
        .where('isDeleted', isEqualTo: false)
        .snapshots()
        .map((snapshot) {
          final posts = snapshot.docs
              .map((doc) => PostModel.fromJson({...doc.data(), 'id': doc.id}))
              .toList();
          posts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return posts;
        });
  }

  Future<void> createPost(PostModel post) async {
    if (Validators.containsUrl(post.content)) {
      throw StateError(AppLocalizations.current.postLinksNotAllowed);
    }
    await _db.collection('posts').doc(post.id).set(post.toJson());
    if (post.isPublished && post.authorUid != null) {
      await addRankPoints(post.authorUid!, Helpers.pointsForPost());
    }
  }

  Future<void> publishPost(String postId) async {
    final post = await getPost(postId);
    if (post == null || post.isPublished) return;
    await _db.collection('posts').doc(postId).update({'isPublished': true});
    if (post.authorUid != null) {
      await addRankPoints(post.authorUid!, Helpers.pointsForPost());
    }
  }

  Future<void> deletePost(String postId) async {
    await _db.collection('posts').doc(postId).update({'isDeleted': true});
  }

  Future<PostModel?> getPost(String postId) async {
    final doc = await _db.collection('posts').doc(postId).get();
    if (!doc.exists) return null;
    return PostModel.fromJson({...doc.data()!, 'id': doc.id});
  }

  Future<void> addToAdminQueue(String postId, String reason) async {
    await _db.collection('admin_queue').doc(postId).set({
      'postId': postId,
      'reason': reason,
      'createdAt': DateTime.now().toIso8601String(),
      'status': 'pending',
    });
  }

  Stream<List<AdminQueueItem>> getAdminQueue() {
    return _db
        .collection('admin_queue')
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map((snapshot) {
          final items = snapshot.docs
              .map((doc) => AdminQueueItem.fromJson(doc.data()))
              .toList();
          items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return items;
        });
  }

  Future<List<AdminQueueItem>> listPendingAdminQueue() async {
    final snapshot = await _db
        .collection('admin_queue')
        .where('status', isEqualTo: 'pending')
        .get();
    final items = snapshot.docs
        .map((doc) => AdminQueueItem.fromJson(doc.data()))
        .toList();
    items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items;
  }

  static const _appConfigCollection = 'app_config';
  static const _appConfigDocId = 'settings';

  Stream<AppConfigModel> watchAppConfig() {
    return _db
        .collection(_appConfigCollection)
        .doc(_appConfigDocId)
        .snapshots()
        .map(_appConfigFromSnapshot);
  }

  Future<AppConfigModel> fetchAppConfig() async {
    final doc =
        await _db.collection(_appConfigCollection).doc(_appConfigDocId).get();
    return _appConfigFromSnapshot(doc);
  }

  AppConfigModel _appConfigFromSnapshot(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    if (!doc.exists || doc.data() == null) {
      return AppConfigModel.defaults;
    }
    final data = doc.data()!;
    return AppConfigModel(
      adsEnabled: data['adsEnabled'] as bool? ?? true,
      appDisabled: data['appDisabled'] as bool? ?? false,
    );
  }

  Future<bool> fetchAdsEnabled() async {
    return (await fetchAppConfig()).adsEnabled;
  }

  Future<bool> fetchAppDisabled() async {
    return (await fetchAppConfig()).appDisabled;
  }

  Future<bool> setAdsEnabled(bool enabled) async {
    await _db.collection(_appConfigCollection).doc(_appConfigDocId).set(
      {
        'adsEnabled': enabled,
        'updatedAt': DateTime.now().toIso8601String(),
      },
      SetOptions(merge: true),
    );
    return enabled;
  }

  Future<bool> setAppDisabled(bool disabled) async {
    await _db.collection(_appConfigCollection).doc(_appConfigDocId).set(
      {
        'appDisabled': disabled,
        'updatedAt': DateTime.now().toIso8601String(),
      },
      SetOptions(merge: true),
    );
    return disabled;
  }

  Future<void> updateAdminQueueStatus(String postId, String status) async {
    await _db.collection('admin_queue').doc(postId).update({'status': status});
  }

  Future<void> updatePostStatus(String postId, bool isDeleted) async {
    await _db.collection('posts').doc(postId).update({'isDeleted': isDeleted});
  }

  Future<void> updatePostContent(String postId, String content) async {
    if (Validators.containsUrl(content)) {
      throw StateError(AppLocalizations.current.postLinksNotAllowed);
    }
    await _db.collection('posts').doc(postId).update({'content': content});
  }

  Future<void> approvePostForAdmin(String postId) async {
    await _db.collection('posts').doc(postId).update({
      'isUnderReview': false,
      'flaggedByCopyright': false,
    });
    await updateAdminQueueStatus(postId, 'approved');
  }

  Future<List<PostModel>> getUnclaimedGuestPosts(
    String deviceId, {
    List<String>? localPostIds,
  }) async {
    final posts = <PostModel>[];
    final seen = <String>{};

    if (localPostIds != null) {
      for (final id in localPostIds) {
        final post = await getPost(id);
        if (post == null || seen.contains(id)) continue;
        if (post.authorUid != null ||
            post.isDeleted ||
            !post.isPublished ||
            post.guestDeviceId != deviceId) {
          continue;
        }
        posts.add(post);
        seen.add(id);
      }
    }

    try {
      final snapshot = await _db
          .collection('posts')
          .where('guestDeviceId', isEqualTo: deviceId)
          .where('isPublished', isEqualTo: true)
          .where('isDeleted', isEqualTo: false)
          .get();
      for (final doc in snapshot.docs) {
        if (seen.contains(doc.id)) continue;
        final post = PostModel.fromJson({...doc.data(), 'id': doc.id});
        if (post.authorUid == null) {
          posts.add(post);
        }
      }
    } catch (_) {
      // إن فشل الاستعلام (مثلاً فهرس غير منشور) نكتفي بالمعرّفات المحلية
    }

    return posts;
  }

  Future<int> claimGuestPosts({
    required String deviceId,
    required String uid,
    required String username,
    String? photoUrl,
    List<String>? localPostIds,
  }) async {
    final posts = await getUnclaimedGuestPosts(
      deviceId,
      localPostIds: localPostIds,
    );
    if (posts.isEmpty) return 0;

    final batch = _db.batch();
    for (final post in posts) {
      batch.update(_db.collection('posts').doc(post.id), {
        'authorUid': uid,
        'authorUsername': username,
        'authorPhotoUrl': photoUrl,
        'guestName': FieldValue.delete(),
        'guestRank': FieldValue.delete(),
        'guestDeviceId': FieldValue.delete(),
      });
    }
    await batch.commit();
    return posts.length;
  }

  static String _progressDocId(
    String positionKey,
    String levelKey,
    int dayNumber,
  ) =>
      '${PositionKeys.normalize(positionKey)}_${levelKey}_$dayNumber';

  static bool _isLegacyLevelDocId(String docId, String levelKey) {
    if (!docId.startsWith('${levelKey}_')) return false;
    final parts = docId.split('_');
    return parts.length == 2 && TrainingLevels.allKeys.contains(parts[0]);
  }

  static bool _belongsToPlan(
    String docId,
    Map<String, dynamic> data,
    String positionKey,
    String levelKey,
  ) {
    final pos = PositionKeys.normalize(positionKey);
    if (docId.startsWith('${pos}_${levelKey}_')) return true;

    final docPos = data['positionKey'] as String?;
    final docLevel = data['levelKey'] as String?;
    if (docPos == pos && docLevel == levelKey) return true;

    if (docPos == null && _isLegacyLevelDocId(docId, levelKey)) return true;

    return false;
  }

  static int? _dayNumberFromDoc(String docId, Map<String, dynamic> data) {
    final fromData = data['dayNumber'] as int?;
    if (fromData != null) return fromData;

    final parts = docId.split('_');
    if (parts.isNotEmpty) {
      return int.tryParse(parts.last);
    }
    return int.tryParse(docId);
  }

  Future<void> markTrainingDayComplete(
    String uid,
    String positionKey,
    String levelKey,
    int dayNumber,
  ) async {
    final pos = PositionKeys.normalize(positionKey);
    await _db
        .collection('users')
        .doc(uid)
        .collection('training_progress')
        .doc(_progressDocId(pos, levelKey, dayNumber))
        .set({
      'dayNumber': dayNumber,
      'positionKey': pos,
      'levelKey': levelKey,
      'completedAt': DateTime.now().toIso8601String(),
    }, SetOptions(merge: true));
    await addRankPoints(uid, Helpers.pointsForTrainingDay());
  }

  Stream<TrainingProgressMap> watchTrainingProgress(
    String uid,
    String positionKey,
    String levelKey,
  ) {
    final pos = PositionKeys.normalize(positionKey);
    return _db
        .collection('users')
        .doc(uid)
        .collection('training_progress')
        .snapshots()
        .map((snapshot) {
      final days = <int, DayProgressModel>{};
      for (final doc in snapshot.docs) {
        final data = doc.data();
        if (!_belongsToPlan(doc.id, data, pos, levelKey)) continue;

        final dayNumber = _dayNumberFromDoc(doc.id, data);
        if (dayNumber == null) continue;

        days[dayNumber] = DayProgressModel.fromJson({
          ...data,
          'dayNumber': dayNumber,
        });
      }
      return TrainingProgressMap(days: days);
    });
  }

  Future<void> markExerciseComplete(
    String uid,
    String positionKey,
    String levelKey,
    int dayNumber,
    String exerciseId,
    List<String> allExerciseIds,
  ) async {
    final pos = PositionKeys.normalize(positionKey);
    final docRef = _db
        .collection('users')
        .doc(uid)
        .collection('training_progress')
        .doc(_progressDocId(pos, levelKey, dayNumber));
    final doc = await docRef.get();
    final existingIds = doc.exists
        ? (doc.data()?['completedExerciseIds'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toSet() ??
            <String>{}
        : <String>{};

    if (existingIds.contains(exerciseId)) return;

    final updatedIds = {...existingIds, exerciseId};
    final allDone = allExerciseIds.every(updatedIds.contains);
    final wasAlreadyComplete = doc.data()?['completedAt'] != null;

    await docRef.set({
      'dayNumber': dayNumber,
      'positionKey': pos,
      'levelKey': levelKey,
      'completedExerciseIds': updatedIds.toList(),
      if (allDone) 'completedAt': DateTime.now().toIso8601String(),
    }, SetOptions(merge: true));

    if (allDone && !wasAlreadyComplete) {
      await addRankPoints(uid, Helpers.pointsForTrainingDay());
    }
  }

  Future<void> markExerciseUncomplete(
    String uid,
    String positionKey,
    String levelKey,
    int dayNumber,
    String exerciseId,
  ) async {
    final pos = PositionKeys.normalize(positionKey);
    final docRef = _db
        .collection('users')
        .doc(uid)
        .collection('training_progress')
        .doc(_progressDocId(pos, levelKey, dayNumber));
    final doc = await docRef.get();
    if (!doc.exists) return;

    final existingIds = (doc.data()?['completedExerciseIds'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toSet() ??
        <String>{};
    if (!existingIds.contains(exerciseId)) return;

    existingIds.remove(exerciseId);
    await docRef.set({
      'dayNumber': dayNumber,
      'positionKey': pos,
      'levelKey': levelKey,
      'completedExerciseIds': existingIds.toList(),
      'completedAt': null,
    }, SetOptions(merge: true));
  }

  Future<void> clearTrainingProgress(
    String uid,
    String positionKey,
    String levelKey,
  ) async {
    final pos = PositionKeys.normalize(positionKey);
    final snapshot = await _db
        .collection('users')
        .doc(uid)
        .collection('training_progress')
        .get();

    final batch = _db.batch();
    var hasWrites = false;
    for (final doc in snapshot.docs) {
      if (_belongsToPlan(doc.id, doc.data(), pos, levelKey)) {
        batch.delete(doc.reference);
        hasWrites = true;
      }
    }
    if (hasWrites) await batch.commit();
  }

  Future<void> migrateLegacyTrainingProgressIfNeeded(
    String uid,
    String positionKey,
  ) async {
    final pos = PositionKeys.normalize(positionKey);
    final collection = _db
        .collection('users')
        .doc(uid)
        .collection('training_progress');
    final snapshot = await collection.get();

    final batch = _db.batch();
    var hasWrites = false;

    for (final doc in snapshot.docs) {
      final data = doc.data();
      if (data['positionKey'] != null) continue;

      final parts = doc.id.split('_');
      if (parts.length != 2 || !TrainingLevels.allKeys.contains(parts[0])) {
        continue;
      }

      final levelKey = parts[0];
      final dayNumber = int.tryParse(parts[1]);
      if (dayNumber == null) continue;

      final newId = _progressDocId(pos, levelKey, dayNumber);
      final newRef = collection.doc(newId);
      if (doc.id != newId) {
        batch.set(newRef, {
          ...data,
          'positionKey': pos,
          'levelKey': levelKey,
          'dayNumber': dayNumber,
        });
        batch.delete(doc.reference);
      } else {
        batch.update(doc.reference, {
          'positionKey': pos,
          'levelKey': levelKey,
        });
      }
      hasWrites = true;
    }

    if (hasWrites) await batch.commit();
  }

  Future<void> deleteUserAccountData(String uid) async {
    final userRef = _db.collection('users').doc(uid);

    final subcollections = ['training_progress', 'followers', 'following'];
    for (final name in subcollections) {
      final snapshot = await userRef.collection(name).get();
      if (snapshot.docs.isEmpty) continue;

      for (var i = 0; i < snapshot.docs.length; i += 400) {
        final batch = _db.batch();
        final chunk = snapshot.docs.skip(i).take(400);
        for (final doc in chunk) {
          batch.delete(doc.reference);
        }
        await batch.commit();
      }
    }

    await userRef.delete();

    final postsSnapshot = await _db
        .collection('posts')
        .where('authorUid', isEqualTo: uid)
        .get();

    for (var i = 0; i < postsSnapshot.docs.length; i += 400) {
      final batch = _db.batch();
      final chunk = postsSnapshot.docs.skip(i).take(400);
      for (final doc in chunk) {
        batch.update(doc.reference, {'isDeleted': true});
      }
      await batch.commit();
    }
  }

  Stream<List<int>> getCompletedDays(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('training_progress')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => doc.data()['dayNumber'] as int)
            .toList());
  }

  Future<void> addComment(CommentModel comment) async {
    final text = comment.content.trim();
    if (text.isEmpty) {
      throw ArgumentError(AppLocalizations.current.emptyCommentError);
    }

    final payload = comment.toJson()..['content'] = text;

    await _db
        .collection('posts')
        .doc(comment.postId)
        .collection('comments')
        .doc(comment.id)
        .set(payload);
    await _db.collection('posts').doc(comment.postId).update({
      'commentsCount': FieldValue.increment(1),
    });
    if (comment.authorUid != null) {
      await addRankPoints(comment.authorUid!, Helpers.pointsForComment());
    }
  }

  Stream<List<CommentModel>> getComments(String postId) {
    return _db
        .collection('posts')
        .doc(postId)
        .collection('comments')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                CommentModel.fromJson({...doc.data(), 'id': doc.id}))
            .where((c) => c.content.trim().isNotEmpty)
            .toList());
  }

  Future<void> likeComment(String postId, String commentId, String uid) async {
    final likeRef = _db
        .collection('posts')
        .doc(postId)
        .collection('comments')
        .doc(commentId)
        .collection('likes')
        .doc(uid);
    final likeDoc = await likeRef.get();
    if (!likeDoc.exists) {
      await likeRef.set({
        'uid': uid,
        'createdAt': DateTime.now().toIso8601String(),
      });
      await _db
          .collection('posts')
          .doc(postId)
          .collection('comments')
          .doc(commentId)
          .update({'likesCount': FieldValue.increment(1)});
    }
  }

  Future<void> unlikeComment(String postId, String commentId, String uid) async {
    final likeRef = _db
        .collection('posts')
        .doc(postId)
        .collection('comments')
        .doc(commentId)
        .collection('likes')
        .doc(uid);
    final likeDoc = await likeRef.get();
    if (likeDoc.exists) {
      await likeRef.delete();
      await _db
          .collection('posts')
          .doc(postId)
          .collection('comments')
          .doc(commentId)
          .update({'likesCount': FieldValue.increment(-1)});
    }
  }

  Future<bool> hasLikedComment(
    String postId,
    String commentId,
    String uid,
  ) async {
    final doc = await _db
        .collection('posts')
        .doc(postId)
        .collection('comments')
        .doc(commentId)
        .collection('likes')
        .doc(uid)
        .get();
    return doc.exists;
  }

  Future<void> likePost(String postId, String uid) async {
    final likeRef = _db
        .collection('posts')
        .doc(postId)
        .collection('likes')
        .doc(uid);
    final likeDoc = await likeRef.get();
    if (!likeDoc.exists) {
      await likeRef.set({'uid': uid, 'createdAt': DateTime.now().toIso8601String()});
      await _db.collection('posts').doc(postId).update({
        'likesCount': FieldValue.increment(1),
      });
      await addRankPoints(uid, Helpers.pointsForLike());
    }
  }

  Future<void> unlikePost(String postId, String uid) async {
    final likeRef = _db
        .collection('posts')
        .doc(postId)
        .collection('likes')
        .doc(uid);
    final likeDoc = await likeRef.get();
    if (likeDoc.exists) {
      await likeRef.delete();
      await _db.collection('posts').doc(postId).update({
        'likesCount': FieldValue.increment(-1),
      });
    }
  }

  Future<bool> hasLiked(String postId, String uid) async {
    final doc = await _db
        .collection('posts')
        .doc(postId)
        .collection('likes')
        .doc(uid)
        .get();
    return doc.exists;
  }

  Stream<List<PostModel>> getUserPosts(String uid) {
    return _db
        .collection('posts')
        .where('authorUid', isEqualTo: uid)
        .where('isPublished', isEqualTo: true)
        .where('isDeleted', isEqualTo: false)
        .snapshots()
        .map((snapshot) {
          final posts = snapshot.docs
              .map((doc) => PostModel.fromJson({...doc.data(), 'id': doc.id}))
              .toList();
          posts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return posts;
        });
  }

  Stream<List<PostModel>> getOwnPostsIncludingPrivate(String uid) {
    return _db
        .collection('posts')
        .where('authorUid', isEqualTo: uid)
        .where('isDeleted', isEqualTo: false)
        .snapshots()
        .map((snapshot) {
          final posts = snapshot.docs
              .map((doc) => PostModel.fromJson({...doc.data(), 'id': doc.id}))
              .toList();
          posts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return posts;
        });
  }

  Stream<List<PostModel>> getGuestDevicePosts(String guestDeviceId) {
    return _db
        .collection('posts')
        .where('guestDeviceId', isEqualTo: guestDeviceId)
        .where('isPublished', isEqualTo: true)
        .where('isDeleted', isEqualTo: false)
        .snapshots()
        .map((snapshot) {
          final posts = snapshot.docs
              .map((doc) => PostModel.fromJson({...doc.data(), 'id': doc.id}))
              .toList();
          posts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return posts;
        });
  }

  /// منشورات المستخدم (بالـ uid) ومنشورات الضيف القديمة (بمعرّف الجهاز).
  Stream<List<PostModel>> getMyPosts(String uid, {String? guestDeviceId}) {
    final uidStream = getOwnPostsIncludingPrivate(uid);
    if (guestDeviceId == null || guestDeviceId.isEmpty) return uidStream;

    final deviceStream = getGuestDevicePosts(guestDeviceId);
    return uidStream.asyncExpand((uidPosts) {
      return deviceStream.map((devicePosts) {
        final byId = <String, PostModel>{
          for (final p in uidPosts) p.id: p,
          for (final p in devicePosts) p.id: p,
        };
        final merged = byId.values.toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return merged;
      });
    });
  }

  Future<List<PostModel>> fetchPostsByIds(List<String> ids) async {
    if (ids.isEmpty) return [];
    final posts = <PostModel>[];
    for (final id in ids) {
      final post = await getPost(id);
      if (post != null &&
          post.isPublished &&
          !post.isDeleted) {
        posts.add(post);
      }
    }
    posts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return posts;
  }

  Stream<List<ReportedAccount>> getReportedAccounts() {
    return _db
        .collection('reported_accounts')
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ReportedAccount.fromJson({...doc.data(), 'uid': doc.id}))
            .toList());
  }

  Future<void> reportAccount(String uid, String reason) async {
    await _db.collection('reported_accounts').doc(uid).set({
      'reason': reason,
      'reportedAt': DateTime.now().toIso8601String(),
      'status': 'pending',
    });
    await updateUser(uid, {'isSuspended': true});
  }

  Future<void> liftSuspension(String uid) async {
    await updateUser(uid, {'isSuspended': false});
    await _db.collection('reported_accounts').doc(uid).update({'status': 'resolved'});
  }

  Future<void> flagPostCopyright(String postId, String uid) async {
    await _db.collection('posts').doc(postId).update({
      'flaggedByCopyright': true,
      'isUnderReview': true,
    });
    await reportAccount(uid, AppLocalizations.current.copyrightReportReason);
    await addToAdminQueue(postId, AppLocalizations.current.copyrightQueueReason);
  }

  Future<bool> isFollowing(String targetUid, String followerUid) async {
    final doc = await _db
        .collection('users')
        .doc(targetUid)
        .collection('followers')
        .doc(followerUid)
        .get();
    return doc.exists;
  }

  Future<bool> areMutual(String aUid, String bUid) async {
    if (aUid.isEmpty || bUid.isEmpty || aUid == bUid) return false;
    final results = await Future.wait([
      isFollowing(aUid, bUid),
      isFollowing(bUid, aUid),
    ]);
    return results[0] && results[1];
  }

  Future<void> follow(String targetUid, String followerUid) async {
    if (targetUid.isEmpty || followerUid.isEmpty || targetUid == followerUid) {
      return;
    }
    final followerRef = _db
        .collection('users')
        .doc(targetUid)
        .collection('followers')
        .doc(followerUid);
    if ((await followerRef.get()).exists) return;

    final now = DateTime.now().toIso8601String();
    final batch = _db.batch();
    batch.set(followerRef, {
      'followerUid': followerUid,
      'createdAt': now,
    });
    batch.set(
      _db.collection('users').doc(followerUid).collection('following').doc(targetUid),
      {
        'targetUid': targetUid,
        'createdAt': now,
      },
    );
    batch.set(
      _db.collection('users').doc(targetUid),
      {'followersCount': FieldValue.increment(1)},
      SetOptions(merge: true),
    );
    batch.set(
      _db.collection('users').doc(followerUid),
      {'followingCount': FieldValue.increment(1)},
      SetOptions(merge: true),
    );
    await batch.commit();
  }

  Future<void> unfollow(String targetUid, String followerUid) async {
    if (targetUid.isEmpty || followerUid.isEmpty || targetUid == followerUid) {
      return;
    }
    final followerRef = _db
        .collection('users')
        .doc(targetUid)
        .collection('followers')
        .doc(followerUid);
    if (!(await followerRef.get()).exists) return;

    final batch = _db.batch();
    batch.delete(followerRef);
    batch.delete(
      _db.collection('users').doc(followerUid).collection('following').doc(targetUid),
    );
    batch.set(
      _db.collection('users').doc(targetUid),
      {'followersCount': FieldValue.increment(-1)},
      SetOptions(merge: true),
    );
    batch.set(
      _db.collection('users').doc(followerUid),
      {'followingCount': FieldValue.increment(-1)},
      SetOptions(merge: true),
    );
    await batch.commit();
  }

  Future<List<UserModel>> listFollowers(String uid, {int limit = 80}) async {
    final snapshot = await _db
        .collection('users')
        .doc(uid)
        .collection('followers')
        .limit(limit)
        .get();
    return _usersFromIds(
      snapshot.docs.map((d) => d.id).toList(),
    );
  }

  /// معرفات المتابعين فقط (لإرسال إشعارات المنشور الجديد).
  Future<List<String>> listFollowerUids(String uid, {int limit = 500}) async {
    if (uid.isEmpty) return const [];
    final snapshot = await _db
        .collection('users')
        .doc(uid)
        .collection('followers')
        .limit(limit)
        .get();
    return snapshot.docs.map((d) => d.id).toList();
  }

  Future<List<UserModel>> listFollowing(String uid, {int limit = 80}) async {
    final snapshot = await _db
        .collection('users')
        .doc(uid)
        .collection('following')
        .limit(limit)
        .get();
    return _usersFromIds(
      snapshot.docs.map((d) => d.id).toList(),
    );
  }

  Future<List<UserModel>> _usersFromIds(List<String> ids) async {
    if (ids.isEmpty) return [];
    final users = <UserModel>[];
    // Firestore whereIn supports max 30; chunk requests.
    for (var i = 0; i < ids.length; i += 30) {
      final chunk = ids.sublist(i, i + 30 > ids.length ? ids.length : i + 30);
      final snaps = await Future.wait(
        chunk.map((id) => _db.collection('users').doc(id).get()),
      );
      for (final snap in snaps) {
        if (!snap.exists || snap.data() == null) continue;
        final data = Map<String, dynamic>.from(snap.data()!);
        data['uid'] ??= snap.id;
        users.add(UserModel.fromJson(data));
      }
    }
    return users;
  }

  Future<List<PostModel>> listAllPostsForAdmin({int limit = 100}) async {
    final snapshot = await _db.collection('posts').limit(limit).get();
    final posts = snapshot.docs
        .map((doc) => PostModel.fromJson({...doc.data(), 'id': doc.id}))
        .toList();
    posts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return posts;
  }

  Future<List<UserModel>> listAllUsersForAdmin({int limit = 100}) async {
    final snapshot = await _db.collection('users').limit(limit).get();
    final users = snapshot.docs
        .map((doc) {
          final data = Map<String, dynamic>.from(doc.data());
          data['uid'] ??= doc.id;
          return UserModel.fromJson(data);
        })
        .toList();
    users.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return users;
  }

  CollectionReference<Map<String, dynamic>> get _ratingAssessments =>
      _db.collection('rating_assessments');

  Future<RatingAssessment?> getRatingAssessment(String id) async {
    final doc = await _ratingAssessments.doc(id).get();
    if (!doc.exists || doc.data() == null) return null;
    return RatingAssessment.fromJson({...doc.data()!, 'id': doc.id});
  }

  Future<List<RatingAssessment>> listRatingAssessmentsForUser(String uid) async {
    try {
      final snapshot = await _ratingAssessments
          .where('uid', isEqualTo: uid)
          .limit(20)
          .get()
          .timeout(const Duration(seconds: 8));
      final items = snapshot.docs
          .map((d) => RatingAssessment.fromJson({...d.data(), 'id': d.id}))
          .toList();
      items.sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
      return items;
    } catch (_) {
      return [];
    }
  }

  Future<RatingAssessment?> latestRatingAssessment(String uid) async {
    final items = await listRatingAssessmentsForUser(uid);
    if (items.isEmpty) return null;
    return items.first;
  }

  Stream<RatingAssessment?> watchLatestRatingAssessment(String uid) async* {
    try {
      await for (final snapshot in _ratingAssessments
          .where('uid', isEqualTo: uid)
          .limit(20)
          .snapshots()) {
        final items = snapshot.docs
            .map((d) => RatingAssessment.fromJson({...d.data(), 'id': d.id}))
            .toList()
          ..sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
        yield items.isEmpty ? null : items.first;
      }
    } catch (_) {
      yield null;
    }
  }

  Future<RatingAssessment?> publishedRatingAssessment(String uid) async {
    final items = await listRatingAssessmentsForUser(uid);
    for (final item in items) {
      if (item.isPublished) return item;
    }
    return null;
  }

  Future<List<RatingAssessment>> listRatingAssessmentsForAdmin({
    int limit = 200,
  }) async {
    final snapshot = await _ratingAssessments
        .limit(limit)
        .get()
        .timeout(const Duration(seconds: 10));
    final items = snapshot.docs
        .map((d) => RatingAssessment.fromJson({...d.data(), 'id': d.id}))
        .toList();
    items.sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
    return items;
  }

  Future<void> submitRatingAssessment(RatingAssessment assessment) async {
    await _ratingAssessments
        .doc(assessment.id)
        .set(assessment.toJson())
        .timeout(const Duration(seconds: 12));
    try {
      await mergeUserFields(assessment.uid, {
        'lastRatingTestAt': assessment.submittedAt.toIso8601String(),
        'latestRatingAssessmentId': assessment.id,
        'latestRatingStatus': assessment.status,
      }).timeout(const Duration(seconds: 8));
    } catch (_) {}
  }

  Future<void> updateRatingAssessment(
    String id,
    Map<String, dynamic> data,
  ) async {
    await _ratingAssessments.doc(id).update(data);
  }

  Future<String> deliverRatingCard({
    required RatingAssessment assessment,
    required String cardImageUrl,
    required String content,
    Map<String, int> scores = const {},
    int? overall,
  }) async {
    final postId = const Uuid().v4();
    final post = PostModel(
      id: postId,
      authorUid: assessment.uid,
      authorUsername: assessment.username,
      authorPhotoUrl: assessment.photoUrl,
      content: content,
      mediaUrl: cardImageUrl,
      mediaType: 'image',
      isPublished: false,
      category: 'skill',
      createdAt: DateTime.now(),
    );
    await createPost(post);
    final now = DateTime.now().toIso8601String();
    await updateRatingAssessment(assessment.id, {
      'cardImageUrl': cardImageUrl,
      'adminPhotoUrl': cardImageUrl,
      'postId': postId,
      'status': RatingAssessment.published,
      'publishedAt': now,
      'reviewedAt': now,
      'scores': scores.isNotEmpty ? scores : assessment.scores,
      'overall': overall ?? assessment.overall,
    });
    final user = await getUser(assessment.uid);
    final userUpdate = <String, dynamic>{
      'ratingCardUrl': cardImageUrl,
      'latestRatingStatus': RatingAssessment.published,
      'ratingScores': scores.isNotEmpty ? scores : assessment.scores,
      if ((overall ?? assessment.overall) != null)
        'ratingOverall': overall ?? assessment.overall,
    };
    if (user == null || !user.hasProfilePhoto) {
      userUpdate['photoUrl'] = cardImageUrl;
    }
    await mergeUserFields(assessment.uid, userUpdate);
    return postId;
  }
}
