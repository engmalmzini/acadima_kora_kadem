import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_decorations.dart';

class CommunityPostSkeleton extends StatelessWidget {
  const CommunityPostSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppDecorations.glassCard(radius: 20),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _ShimmerBox(width: 48, height: 48, radius: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ShimmerBox(width: 120, height: 14, radius: 7),
                    const SizedBox(height: 8),
                    _ShimmerBox(width: 80, height: 10, radius: 5),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _ShimmerBox(width: double.infinity, height: 12, radius: 6),
          const SizedBox(height: 8),
          _ShimmerBox(width: double.infinity, height: 12, radius: 6),
          const SizedBox(height: 8),
          _ShimmerBox(width: 180, height: 12, radius: 6),
          const SizedBox(height: 14),
          _ShimmerBox(width: double.infinity, height: 160, radius: 14),
        ],
      ),
    );
  }
}

class _ShimmerBox extends StatefulWidget {
  final double width;
  final double height;
  final double radius;

  const _ShimmerBox({
    required this.width,
    required this.height,
    required this.radius,
  });

  @override
  State<_ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<_ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            color: Color.lerp(
              AppColors.cardElevated.withValues(alpha: 0.5),
              AppColors.primaryLight.withValues(alpha: 0.25),
              _controller.value,
            ),
          ),
        );
      },
    );
  }
}
