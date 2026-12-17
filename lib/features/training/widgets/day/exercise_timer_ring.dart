import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../l10n/app_localizations.dart';

/// شريط دائري لعرض الوقت المتبقي للتمرين
class ExerciseTimerRing extends StatelessWidget {
  final int remainingSeconds;
  final int totalSeconds;
  final String timeLabel;
  final double size;
  final bool fixedLabelSizes;

  const ExerciseTimerRing({
    super.key,
    required this.remainingSeconds,
    required this.totalSeconds,
    required this.timeLabel,
    this.size = 130,
    this.fixedLabelSizes = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final elapsed = totalSeconds - remainingSeconds;
    final progress =
        totalSeconds > 0 ? elapsed / totalSeconds : 0.0;
    final isDone = remainingSeconds <= 0;
    final percent = (progress * 100).round();
    final timeFontSize = fixedLabelSizes ? 18.0 : size * 0.2;
    final statusFontSize = fixedLabelSizes ? 8.0 : size * 0.09;
    final percentFontSize = fixedLabelSizes ? 7.0 : size * 0.08;
    final strokeWidth = size >= 100 ? 10.0 : 9.0;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: progress),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      builder: (context, animatedProgress, _) {
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: (isDone ? AppColors.success : AppColors.accent)
                          .withValues(alpha: 0.35),
                      blurRadius: 22,
                      spreadRadius: 1,
                    ),
                  ],
                ),
              ),
              CustomPaint(
                size: Size(size, size),
                painter: _TimerRingPainter(
                  progress: animatedProgress,
                  isDone: isDone,
                  strokeWidth: strokeWidth,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    timeLabel,
                    style: TextStyle(
                      fontSize: timeFontSize,
                      fontWeight: FontWeight.w900,
                      color: isDone
                          ? AppColors.success
                          : AppColors.accentBright,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isDone ? l10n.timerDone : l10n.timerRemaining,
                    style: TextStyle(
                      fontSize: statusFontSize,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (!isDone) ...[
                    const SizedBox(height: 2),
                    Text(
                      '$percent%',
                      style: TextStyle(
                        fontSize: percentFontSize,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TimerRingPainter extends CustomPainter {
  final double progress;
  final bool isDone;
  final double strokeWidth;

  _TimerRingPainter({
    required this.progress,
    required this.isDone,
    this.strokeWidth = 9.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;

    final bgPaint = Paint()
      ..color = AppColors.cardElevated
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, bgPaint);

    if (progress <= 0) return;

    final sweepGradient = SweepGradient(
      startAngle: -math.pi / 2,
      colors: isDone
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
  bool shouldRepaint(covariant _TimerRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.isDone != isDone ||
      oldDelegate.strokeWidth != strokeWidth;
}

/// شريط تقدم صغير لموقع التمرين ضمن اليوم
class ExerciseDayProgressBar extends StatelessWidget {
  final int exerciseIndex;
  final int totalExercises;
  final bool compact;

  const ExerciseDayProgressBar({
    super.key,
    required this.exerciseIndex,
    required this.totalExercises,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dayProgress = totalExercises > 0
        ? ((exerciseIndex + 1) / totalExercises).clamp(0.0, 1.0)
        : 0.0;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 12 : 16,
        vertical: compact ? 6 : 10,
      ),
      decoration: BoxDecoration(
        color: AppColors.cardBackground.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(compact ? 12 : 14),
        border: Border.all(
          color: AppColors.primaryLight.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.sports_soccer_rounded,
                size: compact ? 12 : 14,
                color: AppColors.accent,
              ),
              const SizedBox(width: 6),
              Text(
                l10n.exerciseProgress(exerciseIndex + 1, totalExercises),
                style: TextStyle(
                  fontSize: compact ? 11 : 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                l10n.dayProgressPercent((dayProgress * 100).round()),
                style: TextStyle(
                  fontSize: compact ? 10 : 11,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 5 : 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: dayProgress,
              minHeight: compact ? 4 : 5,
              backgroundColor: AppColors.cardElevated,
              color: AppColors.accentBright,
            ),
          ),
        ],
      ),
    );
  }
}
