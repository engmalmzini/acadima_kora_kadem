import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/post_categories.dart';
import '../../../l10n/app_localizations.dart';

class PostCategoryChip extends StatelessWidget {
  final String categoryKey;
  final bool selected;
  final VoidCallback onTap;
  final bool compact;
  final String? labelOverride;

  const PostCategoryChip({
    super.key,
    required this.categoryKey,
    required this.selected,
    required this.onTap,
    this.compact = false,
    this.labelOverride,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = categoryKey == PostCategories.all
        ? AppColors.primary
        : PostCategories.accentColor(categoryKey);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(compact ? 20 : 24),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 12 : 16,
            vertical: compact ? 8 : 10,
          ),
          decoration: BoxDecoration(
            color: selected
                ? color.withValues(alpha: 0.22)
                : AppColors.cardElevated.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(compact ? 20 : 24),
            border: Border.all(
              color: selected
                  ? color.withValues(alpha: 0.85)
                  : AppColors.surfaceBorder.withValues(alpha: 0.55),
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                PostCategories.icon(categoryKey),
                size: compact ? 15 : 17,
                color: selected ? color : AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                labelOverride ?? PostCategories.label(categoryKey, l10n),
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: compact ? 12 : 13,
                  color: selected ? AppColors.textWhite : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PostCategoryBadge extends StatelessWidget {
  final String categoryKey;

  const PostCategoryBadge({super.key, required this.categoryKey});

  @override
  Widget build(BuildContext context) {
    if (categoryKey.isEmpty || categoryKey == PostCategories.post) {
      return const SizedBox.shrink();
    }

    final l10n = context.l10n;
    final color = PostCategories.accentColor(categoryKey);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(PostCategories.icon(categoryKey), size: 11, color: color),
          const SizedBox(width: 4),
          Text(
            PostCategories.label(categoryKey, l10n),
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
