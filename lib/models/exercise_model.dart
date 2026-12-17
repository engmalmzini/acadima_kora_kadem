class ExerciseModel {
  final String id;
  final String name;
  final String description;
  final String targetPosition;
  final int reps;
  final int sets;
  final int durationSeconds;
  final String difficulty;
  final String muscleGroup;
  final String videoAsset;

  const ExerciseModel({
    required this.id,
    required this.name,
    required this.description,
    required this.targetPosition,
    required this.reps,
    required this.sets,
    required this.durationSeconds,
    required this.difficulty,
    required this.muscleGroup,
    required this.videoAsset,
  });

  factory ExerciseModel.fromJson(Map<String, dynamic> json) {
    return ExerciseModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      targetPosition: json['targetPosition'] as String? ?? 'all',
      reps: json['reps'] as int? ?? 0,
      sets: json['sets'] as int? ?? 1,
      durationSeconds: json['durationSeconds'] as int? ?? 60,
      difficulty: json['difficulty'] as String? ?? 'medium',
      muscleGroup: json['muscleGroup'] as String? ?? '',
      videoAsset: json['videoAsset'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'targetPosition': targetPosition,
        'reps': reps,
        'sets': sets,
        'durationSeconds': durationSeconds,
        'difficulty': difficulty,
        'muscleGroup': muscleGroup,
        'videoAsset': videoAsset,
      };
}
