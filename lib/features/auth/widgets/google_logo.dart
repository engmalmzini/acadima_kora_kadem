import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Multicolor Google "G" mark (brand colors).
class GoogleLogo extends StatelessWidget {
  final double size;

  const GoogleLogo({super.key, this.size = 22});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _GoogleLogoPainter(strokeWidth: size * 0.11),
      ),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  _GoogleLogoPainter({required this.strokeWidth});

  final double strokeWidth;

  static const _blue = Color(0xFF4285F4);
  static const _red = Color(0xFFEA4335);
  static const _yellow = Color(0xFFFBBC05);
  static const _green = Color(0xFF34A853);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - strokeWidth / 2;
    final arcRect = Rect.fromCircle(center: center, radius: radius);

    void strokeArc(Color color, double start, double sweep) {
      canvas.drawArc(
        arcRect,
        start,
        sweep,
        false,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.butt,
      );
    }

    // Official G ring segments (approximate angles).
    strokeArc(_red, -math.pi / 2, math.pi * 0.62);
    strokeArc(_yellow, -math.pi / 2 + math.pi * 0.62, math.pi * 0.38);
    strokeArc(_green, math.pi * 0.38, math.pi * 0.42);
    strokeArc(_blue, math.pi * 0.8, math.pi * 0.78);

    // Horizontal bar of the G.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.44,
          size.height * 0.43,
          size.width * 0.38,
          strokeWidth * 0.95,
        ),
        Radius.circular(strokeWidth * 0.2),
      ),
      Paint()..color = _blue,
    );
  }

  @override
  bool shouldRepaint(covariant _GoogleLogoPainter oldDelegate) =>
      oldDelegate.strokeWidth != strokeWidth;
}
