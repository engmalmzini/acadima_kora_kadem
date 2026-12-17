import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';

class PlayerRatingStat {
  const PlayerRatingStat({required this.label, required this.value});

  final String label;
  final int value;
}

/// Original collectible rating card (heater shield). Not a licensed game card.
class PlayerRatingCard extends StatelessWidget {
  const PlayerRatingCard({
    super.key,
    required this.displayName,
    required this.positionLabel,
    required this.overall,
    required this.stats,
    this.photo,
    this.gold = true,
    this.width = 320,
  });

  final String displayName;
  final String positionLabel;
  final int overall;
  final List<PlayerRatingStat> stats;
  final ImageProvider? photo;
  final bool gold;
  final double width;

  @override
  Widget build(BuildContext context) {
    final height = width * (1350 / 900);
    final metal = gold ? const Color(0xFFF2C95C) : const Color(0xFFC0C7D1);
    final metalDeep = gold ? const Color(0xFF9C6616) : const Color(0xFF64748B);
    final left = stats.take(3).toList();
    final right = stats.skip(3).take(3).toList();

    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _ShieldFramePainter(metal: metal, metalDeep: metalDeep),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            width * 0.08,
            width * 0.075,
            width * 0.08,
            width * 0.11,
          ),
          child: ClipPath(
            clipper: HeaterShieldClipper(),
            child: Stack(
              fit: StackFit.expand,
              children: [
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFF1B3A5C),
                        Color(0xFF0C1628),
                        Color(0xFF070B14),
                      ],
                    ),
                  ),
                ),
                Align(
                  alignment: const Alignment(0.45, -0.12),
                  child: _PhotoWell(photo: photo, size: width * 0.62),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(width * 0.07, width * 0.08, 12, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$overall',
                        style: GoogleFonts.cairo(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: width * 0.22,
                          height: 0.9,
                        ),
                      ),
                      Text(
                        positionLabel,
                        style: GoogleFonts.cairo(
                          color: metal,
                          fontWeight: FontWeight.w800,
                          fontSize: width * 0.07,
                        ),
                      ),
                      SizedBox(height: width * 0.03),
                      Container(
                        width: width * 0.12,
                        height: width * 0.12,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: metal, width: 2),
                        ),
                        child: Center(
                          child: Container(
                            width: width * 0.04,
                            height: width * 0.04,
                            decoration: const BoxDecoration(
                              color: AppColors.accentBright,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      Center(
                        child: Text(
                          displayName,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.cairo(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: width * 0.095,
                            shadows: const [
                              Shadow(blurRadius: 8, color: Colors.black87),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: width * 0.03),
                      _StatsPanel(
                        left: left,
                        right: right,
                        metal: metal,
                        width: width,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PhotoWell extends StatelessWidget {
  const _PhotoWell({required this.photo, required this.size});

  final ImageProvider? photo;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (photo != null) {
      return SizedBox(
        width: size,
        height: size * 1.35,
        child: Image(image: photo!, fit: BoxFit.cover),
      );
    }
    return Icon(
      Icons.person_rounded,
      size: size * 0.85,
      color: const Color(0xFF4A6588),
    );
  }
}

class _StatsPanel extends StatelessWidget {
  const _StatsPanel({
    required this.left,
    required this.right,
    required this.metal,
    required this.width,
  });

  final List<PlayerRatingStat> left;
  final List<PlayerRatingStat> right;
  final Color metal;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(top: width * 0.03, bottom: width * 0.02),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0x00070B14),
            Color(0xE6080C16),
            Color(0xF2080C16),
          ],
        ),
      ),
      child: Column(
        children: [
          Container(height: 1.5, color: metal.withValues(alpha: 0.85)),
          SizedBox(height: width * 0.03),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _StatColumn(stats: left, metal: metal, width: width)),
              Container(
                width: 1,
                height: width * 0.28,
                margin: const EdgeInsets.symmetric(horizontal: 8),
                color: metal.withValues(alpha: 0.35),
              ),
              Expanded(child: _StatColumn(stats: right, metal: metal, width: width)),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  const _StatColumn({
    required this.stats,
    required this.metal,
    required this.width,
  });

  final List<PlayerRatingStat> stats;
  final Color metal;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final s in stats)
          Padding(
            padding: EdgeInsets.only(bottom: width * 0.018),
            child: Row(
              children: [
                Text(
                  '${s.value}',
                  style: GoogleFonts.cairo(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: width * 0.055,
                    height: 1,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    s.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.cairo(
                      color: metal,
                      fontWeight: FontWeight.w700,
                      fontSize: width * 0.042,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class HeaterShieldClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) => heaterShieldPath(size);

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

Path heaterShieldPath(Size size) {
  final w = size.width;
  final h = size.height;
  final r = w * 0.10;
  final sideEnd = h * 0.56;
  final path = Path()
    ..moveTo(r, 10)
    ..cubicTo(w * 0.30, -4, w * 0.70, -4, w - r, 10)
    ..cubicTo(w + 4, 34, w + 2, 96, w - 6, sideEnd)
    ..cubicTo(w - 14, h * 0.78, w * 0.70, h - 16, w / 2, h)
    ..cubicTo(w * 0.30, h - 16, 14, h * 0.78, 6, sideEnd)
    ..cubicTo(-2, 96, -4, 34, r, 10)
    ..close();
  return path;
}

class _ShieldFramePainter extends CustomPainter {
  _ShieldFramePainter({required this.metal, required this.metalDeep});

  final Color metal;
  final Color metalDeep;

  @override
  void paint(Canvas canvas, Size size) {
    final outer = heaterShieldPath(size);
    canvas.drawShadow(outer, Colors.black, 16, false);
    canvas.drawPath(outer, Paint()..color = metalDeep);
    canvas.save();
    canvas.translate(size.width * 0.018, size.height * 0.014);
    canvas.drawPath(
      heaterShieldPath(
        Size(size.width * 0.964, size.height * 0.972),
      ),
      Paint()..color = metal,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ShieldFramePainter oldDelegate) =>
      oldDelegate.metal != metal;
}
