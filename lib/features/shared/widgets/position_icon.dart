import 'package:flutter/material.dart';

import '../../../core/constants/position_keys.dart';

/// Visual identity per field position — icon + gradient (no emojis).
class PositionIconStyle {
  const PositionIconStyle({
    required this.icon,
    required this.gradientColors,
    this.iconColor = Colors.white,
  });

  final IconData icon;
  final List<Color> gradientColors;
  final Color iconColor;

  static PositionIconStyle forKey(String positionKey) {
    switch (PositionKeys.normalize(positionKey)) {
      case 'goalkeeper':
        return const PositionIconStyle(
          icon: Icons.back_hand_rounded,
          gradientColors: [Color(0xFF0E7490), Color(0xFF06B6D4)],
        );
      case 'defender':
        return const PositionIconStyle(
          icon: Icons.shield_rounded,
          gradientColors: [Color(0xFF1D4ED8), Color(0xFF3B82F6)],
        );
      case 'forward':
        return const PositionIconStyle(
          icon: Icons.bolt_rounded,
          gradientColors: [Color(0xFFD97706), Color(0xFFF59E0B)],
        );
      case 'midfielder':
      default:
        return const PositionIconStyle(
          icon: Icons.hub_rounded,
          gradientColors: [Color(0xFF6D28D9), Color(0xFF8B5CF6)],
        );
    }
  }
}

/// Circular badge with a position-specific icon and gradient.
class PositionIcon extends StatelessWidget {
  const PositionIcon({
    super.key,
    required this.positionKey,
    this.size = 48,
    this.plain = false,
  });

  final String positionKey;
  final double size;
  final bool plain;

  @override
  Widget build(BuildContext context) {
    final style = PositionIconStyle.forKey(positionKey);
    final iconSize = size * (plain ? 0.72 : 0.46);

    if (plain) {
      return Icon(style.icon, size: iconSize, color: style.gradientColors.last);
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: style.gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: style.gradientColors.first.withValues(alpha: 0.42),
            blurRadius: size * 0.22,
            offset: Offset(0, size * 0.08),
          ),
        ],
      ),
      child: Icon(style.icon, size: iconSize, color: style.iconColor),
    );
  }
}
