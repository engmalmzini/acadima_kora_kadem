import '../../models/rating_assessment_model.dart';
import 'exercise_catalog.dart';
import 'position_keys.dart';

class RatingTestQuestion {
  const RatingTestQuestion({
    required this.id,
    required this.videoCode,
    required this.labelKey,
    required this.howToKey,
  });

  final String id;
  final String videoCode;
  final String labelKey;
  final String howToKey;

  String get assetPath => ExerciseCatalog.videoPath(videoCode);
}

/// ستة اختبارات أسبوعية — فيديوهات التقييم حسب المركز.
class RatingTestCatalog {
  RatingTestCatalog._();

  static const cooldown = Duration(days: 7);

  static const outfield = [
    RatingTestQuestion(
      id: 'pace',
      videoCode: 'rtpace',
      labelKey: 'ratingStatPace',
      howToKey: 'ratingHowToPace',
    ),
    RatingTestQuestion(
      id: 'shooting',
      videoCode: 'rtshoot',
      labelKey: 'ratingStatShooting',
      howToKey: 'ratingHowToShooting',
    ),
    RatingTestQuestion(
      id: 'passing',
      videoCode: 'm6',
      labelKey: 'ratingStatPassing',
      howToKey: 'ratingHowToPassing',
    ),
    RatingTestQuestion(
      id: 'dribbling',
      videoCode: 'rtdrib',
      labelKey: 'ratingStatDribbling',
      howToKey: 'ratingHowToDribbling',
    ),
    RatingTestQuestion(
      id: 'defending',
      videoCode: 'd6',
      labelKey: 'ratingStatDefending',
      howToKey: 'ratingHowToDefending',
    ),
    RatingTestQuestion(
      id: 'physical',
      videoCode: 'v12',
      labelKey: 'ratingStatPhysical',
      howToKey: 'ratingHowToPhysical',
    ),
  ];

  /// 3 خاصة بالحارس + 3 من الاختبارات العامة (سرعة، تمرير، دفاع).
  static const goalkeeper = [
    RatingTestQuestion(
      id: 'stance',
      videoCode: 'rtgks',
      labelKey: 'ratingStatGkStance',
      howToKey: 'ratingHowToStance',
    ),
    RatingTestQuestion(
      id: 'reflexes',
      videoCode: 'rtgkr',
      labelKey: 'ratingStatGkReflexes',
      howToKey: 'ratingHowToReflexes',
    ),
    RatingTestQuestion(
      id: 'handling',
      videoCode: 'rtgh',
      labelKey: 'ratingStatGkHandling',
      howToKey: 'ratingHowToHandling',
    ),
    RatingTestQuestion(
      id: 'pace',
      videoCode: 'rtpace',
      labelKey: 'ratingStatPace',
      howToKey: 'ratingHowToPace',
    ),
    RatingTestQuestion(
      id: 'passing',
      videoCode: 'm6',
      labelKey: 'ratingStatPassing',
      howToKey: 'ratingHowToPassing',
    ),
    RatingTestQuestion(
      id: 'defending',
      videoCode: 'd6',
      labelKey: 'ratingStatDefending',
      howToKey: 'ratingHowToDefending',
    ),
  ];

  static List<RatingTestQuestion> forPosition(String? position) {
    final key = PositionKeys.normalize(position);
    if (key == PositionKeys.goalkeeper) return goalkeeper;
    return outfield;
  }

  static List<String> videoCodesFor(String? position) {
    final seen = <String>{};
    final codes = <String>[];
    for (final q in forPosition(position)) {
      if (seen.add(q.videoCode)) codes.add(q.videoCode);
    }
    return codes;
  }

  static int? cooldownDaysLeft(RatingAssessment latest, [DateTime? now]) {
    final at = now ?? DateTime.now();
    final unlock = latest.submittedAt.add(cooldown);
    final left = unlock.difference(at).inDays + 1;
    if (left <= 0) return null;
    return left;
  }

  static bool canStartNew(RatingAssessment? latest, [DateTime? now]) {
    if (latest == null) return true;
    if (latest.isOpen) return false;
    return cooldownDaysLeft(latest, now) == null;
  }

  static bool opensToResult(RatingAssessment? latest, [DateTime? now]) {
    return latest != null && latest.isPublished && !canStartNew(latest, now);
  }

  static String weekCode(String uid, DateTime now) {
    final week = _isoWeek(now);
    final token = uid.hashCode.abs().toRadixString(36).toUpperCase();
    final short = token.length >= 4 ? token.substring(0, 4) : token.padLeft(4, '0');
    return 'AK-$week$short';
  }

  static int _isoWeek(DateTime date) {
    final utc = DateTime.utc(date.year, date.month, date.day);
    final day = utc.weekday; // 1=Mon
    final thursday = utc.add(Duration(days: 4 - day));
    final first = DateTime.utc(thursday.year, 1, 1);
    return 1 + thursday.difference(first).inDays ~/ 7;
  }
}
