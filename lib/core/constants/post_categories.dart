import '../../l10n/app_localizations.dart';
import 'app_colors.dart';
import 'package:flutter/material.dart';

/// Community post categories.
class PostCategories {
  PostCategories._();

  static const String all = 'all';
  static const String post = 'post';
  static const String skill = 'skill';
  static const String experience = 'experience';
  static const String question = 'question';

  static const String defaultCategory = post;

  static const List<String> filterKeys = [
    all,
    post,
    experience,
    skill,
    question,
  ];

  static const List<String> createKeys = [
    post,
    skill,
    experience,
    question,
  ];

  static String label(String key, AppLocalizations l10n) {
    switch (key) {
      case all:
        return l10n.postCategoryLabel(all);
      case post:
        return l10n.postCategoryLabel(post);
      case skill:
        return l10n.postCategoryLabel(skill);
      case experience:
        return l10n.postCategoryLabel(experience);
      case question:
        return l10n.postCategoryLabel(question);
      default:
        return l10n.postCategoryLabel(post);
    }
  }

  static String filterLabel(String key, AppLocalizations l10n) {
    switch (key) {
      case all:
        return l10n.postCategoryFilterLabel(all);
      case post:
        return l10n.postCategoryFilterLabel(post);
      case skill:
        return l10n.postCategoryFilterLabel(skill);
      case experience:
        return l10n.postCategoryFilterLabel(experience);
      case question:
        return l10n.postCategoryFilterLabel(question);
      default:
        return l10n.postCategoryFilterLabel(post);
    }
  }

  static IconData icon(String key) {
    switch (key) {
      case all:
        return Icons.grid_view_rounded;
      case post:
        return Icons.article_rounded;
      case skill:
        return Icons.sports_soccer_rounded;
      case experience:
        return Icons.auto_stories_rounded;
      case question:
        return Icons.help_outline_rounded;
      default:
        return Icons.article_rounded;
    }
  }

  static Color accentColor(String key) {
    switch (key) {
      case skill:
        return AppColors.accentBright;
      case experience:
        return AppColors.success;
      case question:
        return AppColors.rankGold;
      case post:
      default:
        return AppColors.primaryLight;
    }
  }

  static String hintForCategory(String key, AppLocalizations l10n) {
    switch (key) {
      case skill:
        return l10n.postCategoryHint(skill);
      case experience:
        return l10n.postCategoryHint(experience);
      case question:
        return l10n.postCategoryHint(question);
      case post:
      default:
        return l10n.postCategoryHint(post);
    }
  }
}
