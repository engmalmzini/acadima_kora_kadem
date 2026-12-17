class DayProgressModel {
  final int dayNumber;
  final Set<String> completedExerciseIds;
  final DateTime? completedAt;

  const DayProgressModel({
    required this.dayNumber,
    required this.completedExerciseIds,
    this.completedAt,
  });

  factory DayProgressModel.fromJson(Map<String, dynamic> json) {
    final rawIds = json['completedExerciseIds'];
    final ids = rawIds is List
        ? rawIds.map((e) => e.toString()).toSet()
        : <String>{};
    final completedAtRaw = json['completedAt'];
    return DayProgressModel(
      dayNumber: json['dayNumber'] as int,
      completedExerciseIds: ids,
      completedAt: completedAtRaw != null
          ? DateTime.tryParse(completedAtRaw.toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'dayNumber': dayNumber,
        'completedExerciseIds': completedExerciseIds.toList(),
        if (completedAt != null) 'completedAt': completedAt!.toIso8601String(),
      };

  DayProgressModel copyWith({
    Set<String>? completedExerciseIds,
    DateTime? completedAt,
    bool clearCompletedAt = false,
  }) {
    return DayProgressModel(
      dayNumber: dayNumber,
      completedExerciseIds:
          completedExerciseIds ?? this.completedExerciseIds,
      completedAt: clearCompletedAt ? null : completedAt ?? this.completedAt,
    );
  }
}

class TrainingProgressMap {
  final Map<int, DayProgressModel> days;

  const TrainingProgressMap({required this.days});

  static const empty = TrainingProgressMap(days: {});

  Set<String> completedIdsForDay(int dayNumber) =>
      days[dayNumber]?.completedExerciseIds ?? {};

  /// يدعم الأيام المكتملة سابقاً قبل تتبع التمارين الفردية
  Set<String> effectiveCompletedIds(
    int dayNumber,
    List<String> allExerciseIds,
  ) {
    final day = days[dayNumber];
    if (day == null) return {};
    if (day.completedAt != null &&
        day.completedExerciseIds.isEmpty &&
        allExerciseIds.isNotEmpty) {
      return allExerciseIds.toSet();
    }
    return day.completedExerciseIds;
  }

  bool isDayFullyComplete(int dayNumber, int totalExercises) {
    final day = days[dayNumber];
    if (day == null) return false;
    if (day.completedAt != null) return true;
    if (totalExercises == 0) return false;
    return day.completedExerciseIds.length >= totalExercises;
  }

  DayProgressModel? day(int dayNumber) => days[dayNumber];

  List<int> fullyCompletedDayNumbers() {
    return days.values
        .where((d) => d.completedAt != null)
        .map((d) => d.dayNumber)
        .toList();
  }
}
