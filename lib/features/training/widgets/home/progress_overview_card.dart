import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/training_progress_utils.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../l10n/app_localizations.dart';

class ProgressOverviewCard extends StatelessWidget {
  final double completedDayCredits;
  final int totalDays;
  final double progress;

  const ProgressOverviewCard({
    super.key,
    required this.completedDayCredits,
    required this.totalDays,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final percent = (progress * 100).round();
    final remaining =
        (totalDays - completedDayCredits).clamp(0.0, totalDays.toDouble());
    final completedLabel = formatDayCredits(completedDayCredits);
    final remainingLabel = formatDayCredits(remaining);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: AppDecorations.glassCard(),
      child: Row(
        children: [
          SizedBox(
            width: 88,
            height: 88,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 88,
                  height: 88,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 7,
                    backgroundColor: AppColors.cardElevated,
                    color: AppColors.accentBright,
                    strokeCap: StrokeCap.round,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$percent%',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: AppColors.accentBright,
                      ),
                    ),
                    Text(
                      l10n.progressTitle,
                      style: TextStyle(
                        fontSize: 10,
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              children: [
                _statRow(
                  Icons.check_circle_rounded,
                  l10n.completedDays,
                  completedLabel,
                  AppColors.success,
                ),
                const SizedBox(height: 10),
                _statRow(
                  Icons.flag_rounded,
                  l10n.remainingDays,
                  remainingLabel,
                  AppColors.accent,
                ),
                const SizedBox(height: 10),
                _statRow(
                  Icons.calendar_month_rounded,
                  l10n.fullPlan,
                  l10n.fullPlanDaysCount(totalDays),
                  AppColors.primaryLight,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statRow(IconData icon, String label, String value, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: color),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}
