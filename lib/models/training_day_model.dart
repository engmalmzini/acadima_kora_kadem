import 'exercise_model.dart';

class TrainingDayModel {
  final int dayNumber;
  final String title;
  final String focus;
  final List<ExerciseModel> exercises;
  final int totalDurationMinutes;

  const TrainingDayModel({
    required this.dayNumber,
    required this.title,
    required this.focus,
    required this.exercises,
    required this.totalDurationMinutes,
  });

  factory TrainingDayModel.fromJson(Map<String, dynamic> json) {
    final exercisesList = (json['exercises'] as List<dynamic>?)
            ?.map((e) => ExerciseModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];
    return TrainingDayModel(
      dayNumber: json['dayNumber'] as int,
      title: json['title'] as String,
      focus: json['focus'] as String,
      exercises: exercisesList,
      totalDurationMinutes: json['totalDurationMinutes'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'dayNumber': dayNumber,
        'title': title,
        'focus': focus,
        'exercises': exercises.map((e) => e.toJson()).toList(),
        'totalDurationMinutes': totalDurationMinutes,
      };
}
