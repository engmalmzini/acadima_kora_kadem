import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../l10n/app_localizations.dart';

/// شريط دائري يعرض تقدم اليوم التدريبي
class DayProgressRing extends StatelessWidget {
  final int completedCount;
  final int totalCount;
  final double size;

  const DayProgressRing({
    super.key,
    required this.completedCount,
    required this.totalCount,
    this.size = 120,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final progress = totalCount > 0 ? completedCount / totalCount : 0.0;
    final percent = (progress * 100).round();
    final isComplete = completedCount >= totalCount && totalCount > 0;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: progress),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, animatedProgress, _) {
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // توهج خلفي
              Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: (isComplete
                              ? AppColors.success
                              : AppColors.primary)
                          .withValues(alpha: 0.35),
                      blurRadius: 24,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),
              CustomPaint(
                size: Size(size, size),
                painter: _GradientRingPainter(
                  progress: animatedProgress,
                  isComplete: isComplete,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$percent%',
                    style: TextStyle(
                      fontSize: size * 0.22,
                      fontWeight: FontWeight.w900,
                      color: isComplete
                          ? AppColors.success
                          : AppColors.accentBright,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$completedCount / $totalCount',
                    style: TextStyle(
                      fontSize: size * 0.11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    l10n.exercisesLabel,
                    style: TextStyle(
                      fontSize: size * 0.09,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _GradientRingPainter extends CustomPainter {
  final double progress;
  final bool isComplete;

  _GradientRingPainter({
    required this.progress,
    required this.isComplete,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;
    const strokeWidth = 9.0;

    final bgPaint = Paint()
      ..color = AppColors.cardElevated
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, bgPaint);

    if (progress <= 0) return;

    final sweepGradient = SweepGradient(
      startAngle: -math.pi / 2,
      colors: isComplete
          ? [AppColors.success, Color(0xFF4ADE80)]
          : [AppColors.primary, AppColors.accent, AppColors.accentBright],
    );

    final rect = Rect.fromCircle(center: center, radius: radius);
    final progressPaint = Paint()
      ..shader = sweepGradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _GradientRingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.isComplete != isComplete;
}

/// رأس صفحة اليوم مع الشريط الدائري
class DayProgressHeader extends StatelessWidget {
  final int dayNumber;
  final int completedCount;
  final int totalCount;
  final int durationMinutes;

  const DayProgressHeader({
    super.key,
    required this.dayNumber,
    required this.completedCount,
    required this.totalCount,
    required this.durationMinutes,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final remaining = totalCount - completedCount;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.all(20),
      decoration: AppDecorations.glassCard(),
      child: Row(
        children: [
          DayProgressRing(
            completedCount: completedCount,
            totalCount: totalCount,
            size: 110,
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    gradient: AppDecorations.accentGradient,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    l10n.dayNumber(dayNumber),
                    style: const TextStyle(
                      color: AppColors.navyDeep,
                      fontWeight: FontWeight.w800,
                      fontSize: 11,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.trainingDayTitle(dayNumber),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.trainingDayFocus(dayNumber),
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    height: 1.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _chip(
                      Icons.timer_outlined,
                      l10n.durationMinutesShort(durationMinutes),
                    ),
                    _chip(
                      Icons.fitness_center_rounded,
                      '$totalCount ${l10n.exercisesLabel}',
                    ),
                    if (remaining > 0)
                      _chip(
                        Icons.flag_rounded,
                        l10n.remainingExercises(remaining),
                      ),
                    if (remaining == 0)
                      _chip(Icons.check_circle_rounded, l10n.completedCheck, true),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(IconData icon, String label, [bool success = false]) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: success
            ? AppColors.success.withValues(alpha: 0.15)
            : AppColors.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: success
              ? AppColors.success.withValues(alpha: 0.3)
              : AppColors.primaryLight.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 12,
            color: success ? AppColors.success : AppColors.accent,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: success ? AppColors.success : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
