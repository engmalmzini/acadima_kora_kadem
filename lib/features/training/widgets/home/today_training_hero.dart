import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../models/training_day_model.dart';

class TodayTrainingHero extends StatelessWidget {
  final TrainingDayModel dayData;
  final int currentDay;
  final bool isCompleted;
  final int completedCount;
  final int totalExercises;
  final bool showCompletePrompt;
  final VoidCallback onStart;

  const TodayTrainingHero({
    super.key,
    required this.dayData,
    required this.currentDay,
    required this.isCompleted,
    this.completedCount = 0,
    this.totalExercises = 0,
    this.showCompletePrompt = false,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        decoration: AppDecorations.heroCard,
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _badge(
                  isCompleted ? l10n.completedCheck : l10n.todayTraining,
                  isCompleted ? AppColors.success : null,
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.sports_soccer_rounded,
                        color: Colors.white,
                        size: 14,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        l10n.dayNumber(currentDay),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              l10n.trainingDayTitle(currentDay),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: AppColors.textWhite,
                    fontSize: 22,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.trainingDayFocus(currentDay),
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.88),
                fontSize: 14,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 18),
            if (totalExercises > 0) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: completedCount / totalExercises,
                  minHeight: 6,
                  backgroundColor: Colors.white.withValues(alpha: 0.15),
                  color: isCompleted
                      ? AppColors.success
                      : AppColors.accentBright,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.exercisesCompleted(completedCount, totalExercises),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            if (showCompletePrompt) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.rankGold.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.rankGold.withValues(alpha: 0.5),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      color: AppColors.rankGold,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.halfDayDone,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.95),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 18),
            Row(
              children: [
                _infoTile(
                  Icons.fitness_center_rounded,
                  '${dayData.exercises.length}',
                  l10n.exercisesLabel,
                ),
                const SizedBox(width: 12),
                _infoTile(
                  Icons.timer_outlined,
                  '${dayData.totalDurationMinutes}',
                  l10n.minutesLabel,
                ),
                const SizedBox(width: 12),
                _infoTile(
                  Icons.local_fire_department_rounded,
                  '$currentDay',
                  l10n.dayLabel,
                ),
              ],
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isCompleted
                      ? Colors.white.withValues(alpha: 0.25)
                      : AppColors.textWhite,
                  foregroundColor: isCompleted
                      ? AppColors.textWhite
                      : AppColors.primaryDark,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: onStart,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isCompleted
                          ? Icons.replay_rounded
                          : Icons.play_arrow_rounded,
                      size: 26,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isCompleted
                          ? l10n.reviewTraining
                          : l10n.startTodayTraining,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _badge(String text, Color? color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color != null
            ? color.withValues(alpha: 0.3)
            : AppColors.rankGold.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: color ?? AppColors.rankGold.withValues(alpha: 0.6),
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color ?? AppColors.rankGold,
          fontWeight: FontWeight.w800,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _infoTile(IconData icon, String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white.withValues(alpha: 0.9), size: 18),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 16,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.75),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
