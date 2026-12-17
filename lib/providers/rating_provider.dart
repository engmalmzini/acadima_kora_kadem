import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/rating_test_catalog.dart';
import '../models/rating_assessment_model.dart';
import '../models/user_model.dart';
import 'auth_provider.dart';

enum RatingHomeKind { take, pending, result }

final latestRatingAssessmentProvider =
    StreamProvider<RatingAssessment?>((ref) {
  final uid = ref.watch(authStateProvider).value?.uid;
  if (uid == null) return Stream.value(null);
  return ref.watch(firestoreServiceProvider).watchLatestRatingAssessment(uid);
});

final localRatingAssessmentProvider =
    StateProvider<RatingAssessment?>((ref) => null);

RatingHomeKind ratingHomeKind({
  required UserModel? user,
  required RatingAssessment? latest,
}) {
  if (RatingTestCatalog.opensToResult(latest)) {
    return RatingHomeKind.result;
  }
  if (latest != null && latest.isOpen) {
    return RatingHomeKind.pending;
  }
  if (latest != null && !RatingTestCatalog.canStartNew(latest)) {
    return latest.isPublished ? RatingHomeKind.result : RatingHomeKind.pending;
  }

  final at = user?.lastRatingTestAt;
  if (latest == null && at != null) {
    final stub = RatingAssessment(
      id: user?.latestRatingAssessmentId ?? '',
      uid: user?.uid ?? '',
      displayName: user?.displayName ?? '',
      username: user?.username ?? '',
      position: user?.position ?? '',
      status: user?.latestRatingStatus ?? RatingAssessment.submitted,
      weekCode: '',
      submittedAt: at,
    );
    if (RatingTestCatalog.opensToResult(stub) ||
        (user?.hasRatingCard == true &&
            !RatingTestCatalog.canStartNew(stub))) {
      return RatingHomeKind.result;
    }
    if (!RatingTestCatalog.canStartNew(stub) || stub.isOpen) {
      return RatingHomeKind.pending;
    }
  }

  if (user?.hasRatingCard == true &&
      (user?.latestRatingStatus == RatingAssessment.published)) {
    final at2 = user?.lastRatingTestAt;
    if (at2 != null && RatingTestCatalog.canStartNew(
          RatingAssessment(
            id: '',
            uid: '',
            displayName: '',
            username: '',
            position: '',
            status: RatingAssessment.published,
            weekCode: '',
            submittedAt: at2,
          ),
        )) {
      return RatingHomeKind.take;
    }
    if (at2 != null) return RatingHomeKind.result;
  }

  return RatingHomeKind.take;
}
