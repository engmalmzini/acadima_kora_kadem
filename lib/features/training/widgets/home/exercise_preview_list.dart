import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../models/exercise_model.dart';

class ExercisePreviewList extends StatelessWidget {
  final List<ExerciseModel> exercises;
  final int dayNumber;
  final Set<String> completedExerciseIds;

  const ExercisePreviewList({
    super.key,
    required this.exercises,
    required this.dayNumber,
    this.completedExerciseIds = const {},
  });

  static const _icons = [
    Icons.directions_run_rounded,
    Icons.fitness_center_rounded,
    Icons.sports_martial_arts_rounded,
    Icons.speed_rounded,
    Icons.bolt_rounded,
    Icons.sports_rounded,
    Icons.accessibility_new_rounded,
  ];

  String _exerciseName(ExerciseModel exercise, AppLocalizations l10n) {
    final code = AppLocalizations.videoCodeFromAsset(exercise.videoAsset);
    return code != null ? l10n.exerciseName(code) : exercise.name;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.list_alt_rounded,
                  color: AppColors.accent,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.todayExercises,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      l10n.exercisesInDayCount(exercises.length),
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => context.push('/training/$dayNumber'),
                child: Text(l10n.showAll),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 118,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: exercises.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final exercise = exercises[index];
              final icon = _icons[index % _icons.length];
              final isDone = completedExerciseIds.contains(exercise.id);
              return GestureDetector(
                onTap: () => context.push(
                  '/exercise/$dayNumber/${exercise.id}',
                ),
                child: Container(
                  width: 140,
                  padding: const EdgeInsets.all(14),
                  decoration: AppDecorations.glassCard(radius: 16).copyWith(
                    border: isDone
                        ? Border.all(
                            color: AppColors.success.withValues(alpha: 0.45),
                          )
                        : null,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              gradient: isDone
                                  ? null
                                  : AppDecorations.accentGradient,
                              color: isDone
                                  ? AppColors.success.withValues(alpha: 0.2)
                                  : null,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              isDone ? Icons.check_rounded : icon,
                              color: isDone
                                  ? AppColors.success
                                  : AppColors.navyDeep,
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Text(
                        _exerciseName(exercise, l10n),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.setsGroups(exercise.sets),
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
