import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

/// Reveals a transparent PNG rating card with a slow 30° tilt and orbiting gold streaks.
class AnimatedRatingCard extends StatefulWidget {
  const AnimatedRatingCard({super.key, required this.imageUrl});

  final String imageUrl;

  @override
  State<AnimatedRatingCard> createState() => _AnimatedRatingCardState();
}

class _AnimatedRatingCardState extends State<AnimatedRatingCard>
    with TickerProviderStateMixin {
  static const _tilt = 30 * math.pi / 180;

  late final AnimationController _reveal;
  late final AnimationController _idle;
  late final AnimationController _orbit;
  late final Animation<double> _revealScale;
  late final Animation<double> _revealYaw;
  late final Animation<double> _idleYaw;
  late final Animation<double> _idlePitch;

  @override
  void initState() {
    super.initState();
    _reveal = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _idle = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5600),
    );
    _orbit = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 7200),
    )..repeat();

    _revealScale = CurvedAnimation(parent: _reveal, curve: Curves.easeOutBack);
    _revealYaw = Tween<double>(begin: _tilt * 1.4, end: 0).animate(
      CurvedAnimation(parent: _reveal, curve: Curves.easeOutCubic),
    );
    _idleYaw = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0, end: _tilt).chain(
          CurveTween(curve: Curves.easeOutCubic),
        ),
        weight: 20,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: _tilt, end: 0).chain(
          CurveTween(curve: Curves.easeInOutCubic),
        ),
        weight: 46,
      ),
      TweenSequenceItem(tween: ConstantTween<double>(0), weight: 8),
      TweenSequenceItem(
        tween: Tween<double>(begin: 0, end: -_tilt * 0.55).chain(
          CurveTween(curve: Curves.easeOut),
        ),
        weight: 10,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: -_tilt * 0.55, end: 0).chain(
          CurveTween(curve: Curves.easeInOutCubic),
        ),
        weight: 16,
      ),
    ]).animate(_idle);
    _idlePitch = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0, end: 0.12),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.12, end: -0.08),
        weight: 35,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: -0.08, end: 0),
        weight: 25,
      ),
    ]).animate(CurvedAnimation(parent: _idle, curve: Curves.easeInOut));

    _reveal.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        _idle.repeat();
      }
    });
    _reveal.forward();
  }

  @override
  void dispose() {
    _reveal.dispose();
    _idle.dispose();
    _orbit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_reveal, _idle, _orbit]),
      builder: (context, child) {
        final float = math.sin(_idle.value * math.pi * 2) * 8;
        final yaw = _revealYaw.value + (_reveal.isCompleted ? _idleYaw.value : 0);
        final pitch = _reveal.isCompleted ? _idlePitch.value : 0.0;
        final scale = 0.72 + (_revealScale.value * 0.28);
        final glowPulse = 0.55 + (math.sin(_orbit.value * math.pi * 2) * 0.2);

        final matrix = Matrix4.identity()
          ..setEntry(3, 2, 0.00135)
          ..rotateX(pitch)
          ..rotateY(yaw);

        return LayoutBuilder(
          builder: (context, constraints) {
            final height = math.min(
              constraints.maxHeight / 1.22,
              constraints.maxWidth / 1.06,
            );
            final width = height * 0.68;

            return Center(
              child: Transform.translate(
                offset: Offset(0, float),
                child: Transform(
                  alignment: Alignment.center,
                  transform: matrix,
                  child: Transform.scale(
                    scale: scale,
                    child: SizedBox(
                      width: width * 1.55,
                      height: height * 1.22,
                      child: Stack(
                        alignment: Alignment.center,
                        clipBehavior: Clip.none,
                        children: [
                          CustomPaint(
                            size: Size(width * 1.55, height * 1.22),
                            painter: _OrbitGlowPainter(
                              progress: _orbit.value,
                              intensity: glowPulse,
                            ),
                          ),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFFFC14A)
                                      .withValues(alpha: 0.38 * glowPulse),
                                  blurRadius: 48,
                                  spreadRadius: 6,
                                ),
                                BoxShadow(
                                  color: const Color(0xFFFF8A1A)
                                      .withValues(alpha: 0.22 * glowPulse),
                                  blurRadius: 80,
                                  spreadRadius: 12,
                                ),
                              ],
                            ),
                            child: SizedBox(
                              width: width,
                              height: height,
                              child: child,
                            ),
                          ),
                          SizedBox(
                            width: width,
                            height: height,
                            child: CustomPaint(
                              painter: _SweepShinePainter(progress: _orbit.value),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
      child: CachedNetworkImage(
        imageUrl: widget.imageUrl,
        fit: BoxFit.contain,
        fadeInDuration: Duration.zero,
        placeholder: (context, url) => const Center(
          child: CircularProgressIndicator(color: AppColors.rankGold),
        ),
        errorWidget: (context, url, error) => const Icon(
          Icons.broken_image_outlined,
          color: AppColors.textMuted,
          size: 48,
        ),
      ),
    );
  }
}

class _OrbitGlowPainter extends CustomPainter {
  const _OrbitGlowPainter({
    required this.progress,
    required this.intensity,
  });

  final double progress;
  final double intensity;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.18);
    canvas.scale(1, 0.62);

    final rings = <_Ring>[
      _Ring(radius: size.width * 0.42, width: 5.5, offset: 0, sweep: 1.15),
      _Ring(radius: size.width * 0.36, width: 3.2, offset: 0.38, sweep: 0.85),
      _Ring(radius: size.width * 0.48, width: 2.4, offset: 0.7, sweep: 0.7),
      _Ring(radius: size.width * 0.31, width: 2.0, offset: 1.1, sweep: 0.55),
    ];

    for (final ring in rings) {
      final start = (progress * math.pi * 2) + ring.offset;
      final rect = Rect.fromCircle(center: Offset.zero, radius: ring.radius);
      final glow = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = ring.width + 10
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFFFB020).withValues(alpha: 0.16 * intensity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);
      final core = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = ring.width
        ..strokeCap = StrokeCap.round
        ..shader = SweepGradient(
          startAngle: start,
          colors: [
            Colors.transparent,
            const Color(0xFFFFE7A0).withValues(alpha: 0.15),
            const Color(0xFFFFD56A),
            const Color(0xFFFF9A1F),
            Colors.transparent,
          ],
          stops: const [0.0, 0.18, 0.42, 0.62, 1.0],
          transform: GradientRotation(start),
        ).createShader(rect);

      canvas.drawArc(rect, start, ring.sweep, false, glow);
      canvas.drawArc(rect, start, ring.sweep, false, core);
    }
  }

  @override
  bool shouldRepaint(covariant _OrbitGlowPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.intensity != intensity;
  }
}

class _Ring {
  const _Ring({
    required this.radius,
    required this.width,
    required this.offset,
    required this.sweep,
  });

  final double radius;
  final double width;
  final double offset;
  final double sweep;
}

class _SweepShinePainter extends CustomPainter {
  const _SweepShinePainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final t = (progress * 1.6) % 1.0;
    if (t < 0.12 || t > 0.72) return;
    final x = size.width * ((t - 0.12) / 0.6);
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Colors.transparent,
          Colors.white.withValues(alpha: 0.0),
          Colors.white.withValues(alpha: 0.42),
          const Color(0xFFFFE7A0).withValues(alpha: 0.28),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(x - 36, 0, 72, size.height))
      ..blendMode = BlendMode.plus;
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(-0.35);
    canvas.translate(-size.width / 2, -size.height / 2);
    canvas.drawRect(Rect.fromLTWH(x - 36, -20, 72, size.height + 40), paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SweepShinePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class RatingCardPitchBackdrop extends StatelessWidget {
  const RatingCardPitchBackdrop({super.key});

  @override
  Widget build(BuildContext context) {
    return const CustomPaint(
      painter: _PitchPainter(),
      child: SizedBox.expand(),
    );
  }
}

class _PitchPainter extends CustomPainter {
  const _PitchPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF16301C),
            Color(0xFF0B1A10),
            Color(0xFF07140C),
            Color(0xFF05080A),
          ],
          stops: [0, 0.35, 0.7, 1],
        ).createShader(rect),
    );

    final line = Paint()
      ..color = Colors.white.withValues(alpha: 0.07)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final midY = size.height * 0.58;
    canvas.drawLine(Offset(0, midY), Offset(size.width, midY), line);
    canvas.drawCircle(Offset(size.width / 2, midY), size.width * 0.18, line);
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height * 0.92),
        width: size.width * 0.55,
        height: size.height * 0.22,
      ),
      line,
    );

    final lights = [
      Offset(size.width * 0.18, size.height * 0.08),
      Offset(size.width * 0.82, size.height * 0.1),
      Offset(size.width * 0.5, size.height * 0.02),
    ];
    for (final light in lights) {
      canvas.drawCircle(
        light,
        42,
        Paint()
          ..color = const Color(0xFFFFE7A0).withValues(alpha: 0.12)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 28),
      );
    }

    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, -0.1),
          radius: 1.05,
          colors: [
            Colors.transparent,
            Colors.black.withValues(alpha: 0.55),
          ],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
