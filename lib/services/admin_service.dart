import '../models/admin_queue_model.dart';
import '../models/post_model.dart';
import '../models/rating_assessment_model.dart';
import '../models/user_model.dart';
import 'firestore_service.dart';

/// عمليات لوحة التحكم — Firebase Firestore فقط.
class AdminService {
  AdminService({FirestoreService? firestore})
      : _firestore = firestore ?? FirestoreService();

  final FirestoreService _firestore;

  Future<List<AdminQueueItem>> getPendingQueue() =>
      _firestore.listPendingAdminQueue();

  Future<List<ReportedAccount>> getReportedAccounts() async {
    return _firestore.getReportedAccounts().first;
  }

  Future<PostModel?> getPost(String postId) => _firestore.getPost(postId);

  Future<void> approvePost(String postId) =>
      _firestore.approvePostForAdmin(postId);

  Future<void> removePost(String postId) async {
    await _firestore.updatePostStatus(postId, true);
    await _firestore.updateAdminQueueStatus(postId, 'removed');
  }

  Future<void> liftSuspension(String uid) => _firestore.liftSuspension(uid);

  Future<List<PostModel>> listPosts() => _firestore.listAllPostsForAdmin();

  Future<List<UserModel>> listUsers() => _firestore.listAllUsersForAdmin();

  Future<void> updatePost(String postId, Map<String, dynamic> fields) async {
    if (fields.containsKey('content')) {
      await _firestore.updatePostContent(
        postId,
        fields['content'] as String,
      );
    }
    if (fields.containsKey('isDeleted')) {
      await _firestore.updatePostStatus(postId, fields['isDeleted'] as bool);
    }
  }

  Future<void> updateUser(String uid, Map<String, dynamic> fields) =>
      _firestore.updateUser(uid, fields);

  Future<void> suspendUser(String uid, {String? reason}) =>
      _firestore.reportAccount(uid, reason ?? 'Suspended by admin');

  Future<bool> setAdsEnabled(bool enabled) =>
      _firestore.setAdsEnabled(enabled);

  Future<bool> fetchAdsEnabled() => _firestore.fetchAdsEnabled();

  Future<bool> setAppDisabled(bool disabled) =>
      _firestore.setAppDisabled(disabled);

  Future<bool> fetchAppDisabled() => _firestore.fetchAppDisabled();

  Future<UserModel?> getUser(String uid) => _firestore.getUser(uid);

  Future<List<RatingAssessment>> listRatingAssessments() =>
      _firestore.listRatingAssessmentsForAdmin();

  Future<RatingAssessment?> getRatingAssessment(String id) =>
      _firestore.getRatingAssessment(id);

  Future<void> updateRatingAssessment(String id, Map<String, dynamic> data) =>
      _firestore.updateRatingAssessment(id, data);

  Future<String> deliverRatingCard({
    required RatingAssessment assessment,
    required String cardImageUrl,
    required String content,
    Map<String, int> scores = const {},
    int? overall,
  }) {
    final mergedScores = scores.isNotEmpty ? scores : assessment.scores;
    final mergedOverall = overall ?? assessment.overall;
    return _firestore.deliverRatingCard(
      assessment: assessment,
      cardImageUrl: cardImageUrl,
      content: content,
      scores: mergedScores,
      overall: mergedOverall,
    );
  }

  Future<void> publishPost(String postId) => _firestore.publishPost(postId);
}
