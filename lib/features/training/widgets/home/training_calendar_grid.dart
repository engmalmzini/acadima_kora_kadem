import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../l10n/app_localizations.dart';

class TrainingCalendarGrid extends StatelessWidget {
  final int currentDay;
  final List<int> completedDays;
  final int totalDays;

  const TrainingCalendarGrid({
    super.key,
    required this.currentDay,
    required this.completedDays,
    required this.totalDays,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.calendar_month_rounded,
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
                      l10n.calendarJourneyTitle,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      l10n.calendarPickDaySubtitle,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _legendRow(l10n),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: AppDecorations.glassCard(radius: 18),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 6,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1,
              ),
              itemCount: totalDays,
              itemBuilder: (context, index) {
                final day = index + 1;
                final isCompleted = completedDays.contains(day);
                final isCurrent = day == currentDay;
                return _DayCell(
                  day: day,
                  isCurrent: isCurrent,
                  isCompleted: isCompleted,
                  onTap: () => context.push('/training/$day'),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _legendRow(AppLocalizations l10n) {
    return Row(
      children: [
        _legendDot(AppColors.accentBright, l10n.calendarLegendCurrent),
        const SizedBox(width: 16),
        _legendDot(AppColors.primaryLight, l10n.calendarLegendCompleted),
        const SizedBox(width: 16),
        _legendDot(AppColors.cardElevated, l10n.calendarLegendUpcoming),
      ],
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: color == AppColors.cardElevated
                ? Border.all(color: AppColors.surfaceBorder)
                : null,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: AppColors.textMuted,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  final int day;
  final bool isCurrent;
  final bool isCompleted;
  final VoidCallback onTap;

  const _DayCell({
    required this.day,
    required this.isCurrent,
    required this.isCompleted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: AppDecorations.dayChip(isCurrent, isCompleted),
        child: Center(
          child: isCompleted
              ? const Icon(
                  Icons.check_rounded,
                  color: AppColors.textWhite,
                  size: 18,
                )
              : Text(
                  '$day',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: isCurrent
                        ? AppColors.navyDeep
                        : AppColors.textSecondary,
                  ),
                ),
        ),
      ),
    );
  }
}
