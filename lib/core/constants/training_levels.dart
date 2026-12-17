import '../../l10n/app_localizations.dart';

/// Training plan levels — each level has an independent 30-day plan.
class TrainingLevels {
  static const beginnerKey = 'beginner';
  static const intermediateKey = 'intermediate';
  static const skilledKey = 'skilled';
  static const professionalKey = 'professional';

  static const defaultKey = beginnerKey;

  static const allKeys = [
    beginnerKey,
    intermediateKey,
    skilledKey,
    professionalKey,
  ];

  static String labelFor(String key, AppLocalizations l10n) =>
      l10n.trainingLevelLabel(key);

  static String descriptionFor(String key, AppLocalizations l10n) =>
      l10n.trainingLevelDescription(key);

  static String durationHintFor(String key, AppLocalizations l10n) =>
      l10n.trainingLevelDuration(key);

  static String fromArabicLabel(String label) {
    const legacy = {
      'مبتدئ': beginnerKey,
      'متوسط': intermediateKey,
      'مهاري': skilledKey,
      'محترف': professionalKey,
    };
    return legacy[label] ?? defaultKey;
  }
}
