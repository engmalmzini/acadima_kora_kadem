import '../constants/training_data.dart';
import '../../models/day_progress_model.dart';

/// رصيد اليوم في الخطة: يوم كامل أو نصف يوم عند إنجاز 50%+
double dayCreditForCounts(int completedCount, int totalCount) {
  if (totalCount <= 0) return 0;
  final fraction = completedCount / totalCount;
  if (fraction >= 1.0) return 1.0;
  if (fraction >= 0.5) return 0.5;
  return 0.0;
}

int completedCountForDay(
  TrainingProgressMap progress,
  int dayNumber,
  List<String> exerciseIds,
) {
  final completed = progress.effectiveCompletedIds(dayNumber, exerciseIds);
  return exerciseIds.where(completed.contains).length;
}

double calculatePlanProgress(
  TrainingProgressMap progress,
  String position,
  String levelKey,
) {
  double credits = 0;
  for (var day = 1; day <= TrainingData.totalDays; day++) {
    final exercises = TrainingData.getDay(day, position, levelKey).exercises;
    final count = completedCountForDay(
      progress,
      day,
      exercises.map((e) => e.id).toList(),
    );
    credits += dayCreditForCounts(count, exercises.length);
  }
  return credits / TrainingData.totalDays;
}

double totalDayCredits(
  TrainingProgressMap progress,
  String position,
  String levelKey,
) {
  double credits = 0;
  for (var day = 1; day <= TrainingData.totalDays; day++) {
    final exercises = TrainingData.getDay(day, position, levelKey).exercises;
    final count = completedCountForDay(
      progress,
      day,
      exercises.map((e) => e.id).toList(),
    );
    credits += dayCreditForCounts(count, exercises.length);
  }
  return credits;
}

int countFullyCompletedDays(
  TrainingProgressMap progress,
  String position,
  String levelKey,
) {
  var count = 0;
  for (var day = 1; day <= TrainingData.totalDays; day++) {
    final exercises = TrainingData.getDay(day, position, levelKey).exercises;
    if (progress.isDayFullyComplete(day, exercises.length)) {
      count++;
    }
  }
  return count;
}

String formatDayCredits(double credits) {
  if (credits == credits.roundToDouble()) {
    return '${credits.round()}';
  }
  return credits.toStringAsFixed(1);
}

TrainingProgressMap mergeTrainingProgress(
  TrainingProgressMap local,
  TrainingProgressMap remote,
) {
  final merged = <int, DayProgressModel>{};

  for (var day = 1; day <= TrainingData.totalDays; day++) {
    final localDay = local.days[day];
    final remoteDay = remote.days[day];
    if (localDay == null && remoteDay == null) continue;

    final ids = <String>{
      ...localDay?.completedExerciseIds ?? {},
      ...remoteDay?.completedExerciseIds ?? {},
    };
    final completedAt = localDay?.completedAt ?? remoteDay?.completedAt;

    if (ids.isNotEmpty || completedAt != null) {
      merged[day] = DayProgressModel(
        dayNumber: day,
        completedExerciseIds: ids,
        completedAt: completedAt,
      );
    }
  }

  return TrainingProgressMap(days: merged);
}

bool isDayHalfOrMoreDone(
  TrainingProgressMap progress,
  int dayNumber,
  List<String> exerciseIds,
) {
  if (exerciseIds.isEmpty) return false;
  if (progress.isDayFullyComplete(dayNumber, exerciseIds.length)) return true;
  final count = completedCountForDay(progress, dayNumber, exerciseIds);
  return count >= exerciseIds.length / 2;
}
