import '../../l10n/app_localizations.dart';

class Helpers {
  static String calculateRank(int points, AppLocalizations l10n) {
    if (points < 100) return l10n.rankBeginner;
    if (points < 300) return l10n.rankAmateur;
    if (points < 600) return l10n.rankIntermediate;
    if (points < 1000) return l10n.rankProfessional;
    return '${l10n.rankStar} ⭐';
  }

  static int pointsForTrainingDay() => 10;
  static int pointsForPost() => 5;
  static int pointsForComment() => 2;
  static int pointsForLike() => 1;
  static int pointsForRewardedAd() => 5;

  static const List<String> suspiciousKeywords = [
    'مباراة',
    'دوري',
    'كأس',
    'بث',
    'live',
    'match',
    'highlights',
  ];

  static bool containsSuspiciousContent(String content) {
    final lower = content.toLowerCase();
    return suspiciousKeywords.any((k) => lower.contains(k.toLowerCase()));
  }

  static String formatDuration(int seconds, AppLocalizations l10n) =>
      l10n.formatDuration(seconds);

  static String formatSetsReps(int sets, int reps, AppLocalizations l10n) =>
      l10n.formatSetsReps(sets, reps);
}
