import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/training_data.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../core/utils/helpers.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../models/exercise_model.dart';

class ExerciseTimelineCard extends StatelessWidget {
  final ExerciseModel exercise;
  final int index;
  final int totalCount;
  final bool isDone;
  final bool isNext;
  final bool isLast;
  final VoidCallback onTap;

  const ExerciseTimelineCard({
    super.key,
    required this.exercise,
    required this.index,
    required this.totalCount,
    required this.isDone,
    required this.isNext,
    required this.isLast,
    required this.onTap,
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

  String _exerciseDescription(ExerciseModel exercise, AppLocalizations l10n) {
    final code = AppLocalizations.videoCodeFromAsset(exercise.videoAsset);
    return code != null ? l10n.exerciseDescription(code) : exercise.description;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final icon = _icons[index % _icons.length];

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 36,
            child: Column(
              children: [
                _TimelineNode(
                  index: index + 1,
                  isDone: isDone,
                  isNext: isNext,
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            isDone
                                ? AppColors.success.withValues(alpha: 0.6)
                                : AppColors.surfaceBorder,
                            AppColors.surfaceBorder.withValues(alpha: 0.3),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(18),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDone
                          ? AppColors.success.withValues(alpha: 0.08)
                          : isNext
                              ? AppColors.primary.withValues(alpha: 0.12)
                              : AppColors.cardBackground.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isDone
                            ? AppColors.success.withValues(alpha: 0.4)
                            : isNext
                                ? AppColors.accent.withValues(alpha: 0.5)
                                : AppColors.surfaceBorder.withValues(alpha: 0.6),
                        width: isNext ? 1.5 : 1,
                      ),
                      boxShadow: isNext
                          ? [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.15),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : null,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            gradient: isDone
                                ? null
                                : isNext
                                    ? AppDecorations.accentGradient
                                    : null,
                            color: isDone
                                ? AppColors.success.withValues(alpha: 0.2)
                                : isNext
                                    ? null
                                    : AppColors.cardElevated,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            isDone ? Icons.check_rounded : icon,
                            color: isDone
                                ? AppColors.success
                                : isNext
                                    ? AppColors.navyDeep
                                    : AppColors.accent,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      _exerciseName(exercise, l10n),
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                        color: isDone
                                            ? AppColors.textSecondary
                                            : AppColors.textWhite,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (isNext && !isDone)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.accentBright
                                            .withValues(alpha: 0.2),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        l10n.nextExerciseLabel,
                                        style: TextStyle(
                                          color: AppColors.accentBright,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _exerciseDescription(exercise, l10n),
                                style: TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 12,
                                  height: 1.3,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  _metaChip(
                                    Helpers.formatSetsReps(
                                      exercise.sets,
                                      exercise.reps,
                                      l10n,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  _metaChip(
                                    Helpers.formatDuration(
                                      exercise.durationSeconds,
                                      l10n,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  _metaChip(
                                    l10n.difficultyLabel(exercise.difficulty),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        _ActionButton(isDone: isDone),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _metaChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.cardElevated.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _TimelineNode extends StatelessWidget {
  final int index;
  final bool isDone;
  final bool isNext;

  const _TimelineNode({
    required this.index,
    required this.isDone,
    required this.isNext,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: isDone
            ? const LinearGradient(
                colors: [AppColors.success, Color(0xFF4ADE80)],
              )
            : isNext
                ? AppDecorations.heroGradient
                : null,
        color: isDone || isNext ? null : AppColors.cardElevated,
        border: isDone || isNext
            ? null
            : Border.all(color: AppColors.surfaceBorder),
        boxShadow: isNext
            ? [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.4),
                  blurRadius: 8,
                ),
              ]
            : null,
      ),
      child: Center(
        child: isDone
            ? const Icon(Icons.check_rounded, color: Colors.white, size: 16)
            : Text(
                '$index',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  color: isNext ? Colors.white : AppColors.textMuted,
                ),
              ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final bool isDone;

  const _ActionButton({required this.isDone});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: isDone
            ? AppColors.success.withValues(alpha: 0.15)
            : AppColors.primary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        isDone ? Icons.replay_rounded : Icons.play_arrow_rounded,
        color: isDone ? AppColors.success : Colors.white,
        size: 22,
      ),
    );
  }
}

class ExerciseSectionTitle extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final int count;

  const ExerciseSectionTitle({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.accent, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.cardElevated,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$count',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: AppColors.accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
