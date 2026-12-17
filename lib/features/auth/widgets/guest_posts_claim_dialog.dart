import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../l10n/app_localizations.dart';

class GuestPostsClaimDialog extends StatelessWidget {
  final int postCount;

  const GuestPostsClaimDialog({super.key, required this.postCount});

  static Future<bool?> show(BuildContext context, {required int postCount}) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => GuestPostsClaimDialog(postCount: postCount),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      backgroundColor: AppColors.cardBackground,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: AppDecorations.heroGradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.forum_rounded, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              l10n.guestPostsClaimTitle,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
            ),
          ),
        ],
      ),
      content: Text(
        l10n.guestPostsClaimBody(postCount),
        style: TextStyle(
          color: AppColors.textSecondary,
          height: 1.5,
          fontSize: 14,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.guestPostsClaimNo),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.guestPostsClaimYes),
        ),
      ],
    );
  }
}
