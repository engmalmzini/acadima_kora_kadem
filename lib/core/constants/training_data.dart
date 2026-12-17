import 'dart:math';
import '../../l10n/app_localizations.dart';
import '../../models/exercise_model.dart';
import '../../models/training_day_model.dart';
import 'exercise_catalog.dart';
import 'training_levels.dart';

/// خطة التدريب 30 يوم — كل مستوى له خطة مستقلة بشدة ومدة مختلفة
class TrainingData {
  static const int totalDays = 30;
  static const warmupMuscleGroup = 'warmup';
  static const positionMuscleGroup = 'position';

  static List<TrainingDayModel> allDaysForPosition(
    String arabicPosition,
    String levelKey,
  ) =>
      List.generate(
        totalDays,
        (i) => getDay(i + 1, arabicPosition, levelKey),
      );

  static TrainingDayModel getDay(
    int dayNumber,
    String arabicPosition,
    String levelKey,
  ) {
    if (dayNumber < 1 || dayNumber > totalDays) {
      throw ArgumentError(
        AppLocalizations.current.dayInvalidRange(totalDays),
      );
    }

    final positionKey = ExerciseCatalog.normalizePositionKey(arabicPosition);
    final exercises = getExercisesForDay(dayNumber, positionKey, levelKey);

    final focus = _focusForDay(dayNumber);
    final title = _titleForDay(dayNumber);
    final totalMinutes = exercises.fold<int>(
      0,
      (sum, e) => sum + (e.durationSeconds ~/ 60) * e.sets,
    );

    return TrainingDayModel(
      dayNumber: dayNumber,
      title: title,
      focus: focus,
      exercises: exercises,
      totalDurationMinutes: totalMinutes.clamp(1, 120),
    );
  }

  static List<ExerciseModel> exercisesForDay(
    int dayNumber,
    String arabicPosition,
    String levelKey,
  ) {
    final positionKey = ExerciseCatalog.normalizePositionKey(arabicPosition);
    return getExercisesForDay(dayNumber, positionKey, levelKey);
  }

  static ExerciseModel? findExercise(
    int dayNumber,
    String arabicPosition,
    String exerciseId,
    String levelKey,
  ) {
    final exercises = exercisesForDay(dayNumber, arabicPosition, levelKey);
    try {
      return exercises.firstWhere((e) => e.id == exerciseId);
    } catch (_) {
      return null;
    }
  }

  /// منطق getExercisesForDay من ExerciseData.java
  static List<ExerciseModel> getExercisesForDay(
    int day,
    String positionKey,
    String levelKey,
  ) {
    final exercises = <ExerciseModel>[];
    final dayRandom = Random(day * 31 + levelKey.hashCode);
    final levelOffset = _levelOffset(levelKey);
    final levelFactor = _levelFactor(levelKey);
    final dayFactor = 1 + (day ~/ 5);
    final exerciseSets = _setsForLevel(levelKey);

    final warmupIndices =
        _randomIndices(ExerciseCatalog.warmupCodes.length, 3, dayRandom);

    for (var i = 0; i < warmupIndices.length; i++) {
      final idx = warmupIndices[i];
      final videoCode = ExerciseCatalog.warmupCodes[idx];

      int baseWarmupDuration;
      if (idx % 3 == 0) {
        baseWarmupDuration = 1;
      } else if (idx % 3 == 1) {
        baseWarmupDuration = 2;
      } else {
        baseWarmupDuration = 3;
      }

      var adjustedDuration = baseWarmupDuration;
      adjustedDuration += (levelFactor - 1) ~/ 2;
      adjustedDuration += (dayFactor - 1) ~/ 3;
      adjustedDuration = adjustedDuration.clamp(1, 8);

      int baseWarmupRepetitions;
      if (idx % 4 == 0) {
        baseWarmupRepetitions = 1;
      } else if (idx % 4 == 1) {
        baseWarmupRepetitions = 2;
      } else if (idx % 4 == 2) {
        baseWarmupRepetitions = 1;
      } else {
        baseWarmupRepetitions = 3;
      }

      var adjustedRepetitions = baseWarmupRepetitions;
      if (levelFactor >= 3 && dayRandom.nextBool()) adjustedRepetitions += 1;
      if (dayFactor >= 3 && dayRandom.nextBool()) adjustedRepetitions += 1;
      adjustedRepetitions = adjustedRepetitions.clamp(1, 6);

      exercises.add(_buildExercise(
        id: day * 10000 + levelOffset * 1000 + i,
        videoCode: videoCode,
        targetPosition: 'all',
        durationMinutes: adjustedDuration,
        repetitions: adjustedRepetitions,
        sets: exerciseSets,
        levelKey: levelKey,
      ));
    }

    final positionCodes = ExerciseCatalog.positionCodes(positionKey);
    final positionIndices =
        _randomIndices(positionCodes.length, 4, dayRandom);

    for (var i = 0; i < positionIndices.length; i++) {
      final idx = positionIndices[i];
      final videoCode = positionCodes[idx];
      final exerciseVariance = idx % 5;

      int baseDuration;
      switch (exerciseVariance) {
        case 0:
          baseDuration = 2;
          break;
        case 1:
          baseDuration = 3;
          break;
        case 2:
          baseDuration = 4;
          break;
        case 3:
          baseDuration = 5;
          break;
        default:
          baseDuration = 6;
      }

      final levelDurationBonus = _levelDurationBonus(levelKey);
      final dayDurationBonus = _dayDurationBonus(day);
      final randomVariance = dayRandom.nextInt(3) - 1;
      var finalDuration =
          baseDuration + levelDurationBonus + dayDurationBonus + randomVariance;
      finalDuration = finalDuration.clamp(2, 20);

      int baseRepetitions;
      switch (exerciseVariance) {
        case 0:
          baseRepetitions = 3;
          break;
        case 1:
          baseRepetitions = 2;
          break;
        case 2:
          baseRepetitions = 2;
          break;
        case 3:
          baseRepetitions = 1;
          break;
        default:
          baseRepetitions = 1;
      }

      final levelRepBonus = _levelRepBonus(levelKey);
      final dayRepBonus = _dayRepBonus(day);
      final randomRepVariance = dayRandom.nextInt(2);
      var finalRepetitions =
          baseRepetitions + levelRepBonus + dayRepBonus + randomRepVariance;
      finalRepetitions = finalRepetitions.clamp(1, 10);

      if (day <= 3 && levelKey == TrainingLevels.beginnerKey) {
        finalDuration = min(finalDuration, 5);
        finalRepetitions = min(finalRepetitions, 3);
      }

      exercises.add(_buildExercise(
        id: day * 10000 + levelOffset * 1000 + 500 + idx,
        videoCode: videoCode,
        targetPosition: positionKey,
        durationMinutes: finalDuration,
        repetitions: finalRepetitions,
        sets: exerciseSets,
        levelKey: levelKey,
      ));
    }

    return exercises;
  }

  static ExerciseModel _buildExercise({
    required int id,
    required String videoCode,
    required String targetPosition,
    required int durationMinutes,
    required int repetitions,
    required int sets,
    required String levelKey,
  }) {
    return ExerciseModel(
      id: id.toString(),
      name: ExerciseCatalog.nameFor(videoCode),
      description: ExerciseCatalog.descriptionFor(videoCode),
      targetPosition: targetPosition,
      reps: repetitions,
      sets: sets,
      durationSeconds: durationMinutes * 60,
      difficulty: _difficultyFor(durationMinutes, repetitions, levelKey),
      muscleGroup: ExerciseCatalog.isWarmup(videoCode)
          ? warmupMuscleGroup
          : positionMuscleGroup,
      videoAsset: ExerciseCatalog.videoPath(videoCode),
    );
  }

  static int _levelOffset(String levelKey) {
    switch (levelKey) {
      case TrainingLevels.intermediateKey:
        return 1;
      case TrainingLevels.skilledKey:
        return 2;
      case TrainingLevels.professionalKey:
        return 3;
      default:
        return 0;
    }
  }

  static int _setsForLevel(String levelKey) {
    switch (levelKey) {
      case TrainingLevels.skilledKey:
        return 2;
      case TrainingLevels.professionalKey:
        return 2;
      default:
        return 1;
    }
  }

  static int _levelFactor(String levelKey) {
    switch (levelKey) {
      case TrainingLevels.intermediateKey:
        return 2;
      case TrainingLevels.skilledKey:
        return 3;
      case TrainingLevels.professionalKey:
        return 4;
      default:
        return 1;
    }
  }

  static int _levelDurationBonus(String levelKey) {
    switch (levelKey) {
      case TrainingLevels.intermediateKey:
        return 1;
      case TrainingLevels.skilledKey:
        return 2;
      case TrainingLevels.professionalKey:
        return 3;
      default:
        return 0;
    }
  }

  static int _dayDurationBonus(int day) {
    if (day <= 5) return 0;
    if (day <= 10) return 1;
    if (day <= 15) return 2;
    if (day <= 20) return 3;
    return 4;
  }

  static int _levelRepBonus(String levelKey) {
    switch (levelKey) {
      case TrainingLevels.intermediateKey:
        return 1;
      case TrainingLevels.skilledKey:
        return 2;
      case TrainingLevels.professionalKey:
        return 3;
      default:
        return 0;
    }
  }

  static int _dayRepBonus(int day) {
    if (day <= 5) return 0;
    if (day <= 10) return 1;
    if (day <= 15) return 1;
    if (day <= 20) return 2;
    return 2;
  }

  static List<int> _randomIndices(int max, int count, Random rand) {
    final indices = List<int>.generate(max, (i) => i);
    indices.shuffle(rand);
    return indices.sublist(0, min(count, max));
  }

  static String _difficultyFor(
    int minutes,
    int reps,
    String levelKey,
  ) {
    final levelBoost = _levelOffset(levelKey);
    final score = minutes + reps + levelBoost;
    if (score <= 4) return 'easy';
    if (score <= 8) return 'medium';
    return 'hard';
  }

  static String _focusForDay(int day) {
    if (day <= 7) return 'الأساسيات والإحماء';
    if (day <= 14) return 'التحكم بالكرة والتمرير';
    if (day <= 21) return 'السرعة والقدرة البدنية';
    return 'التكتيك والمهارات المتقدمة';
  }

  static String _titleForDay(int day) {
    const titles = [
      'بداية قوية', 'تنشيط العضلات', 'مرونة وتوازن', 'قوة أساسية',
      'تحكم أولي', 'استمرارية', 'مراجعة الأسبوع الأول',
      'تمرير قصير', 'تمرير طويل', 'استلام وتمرير', 'تحكم بالكرة',
      'مراوغة بسيطة', 'تكتيك تمرير', 'مراجعة الأسبوع الثاني',
      'سرعة انطلاق', 'تغيير اتجاه', 'قدرة تحمل', 'قفز وقوة',
      'تسارع', 'رد فعل', 'لياقة عالية', 'مراجعة الأسبوع الثالث',
      'مهارات متقدمة', 'تكتيك هجومي', 'تكتيك دفاعي', 'لعب جماعي',
      'إنهاء هجوم', 'ضغط عالي', 'محاكاة مباراة', 'التحدي النهائي',
    ];
    return titles[day - 1];
  }
}
