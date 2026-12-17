import 'position_keys.dart';
import 'training_levels.dart';

/// مفتاح تقدم مستقل لكل مركز + مستوى (مثال: goalkeeper_beginner).
class TrainingProgressKeys {
  TrainingProgressKeys._();

  static String forPlan(String positionKey, String levelKey) =>
      '${PositionKeys.normalize(positionKey)}_$levelKey';

  static ({String position, String level}) parse(String scopeKey) {
    for (final level in TrainingLevels.allKeys) {
      final suffix = '_$level';
      if (!scopeKey.endsWith(suffix)) continue;
      final position = scopeKey.substring(0, scopeKey.length - suffix.length);
      if (PositionKeys.all.contains(position)) {
        return (position: position, level: level);
      }
    }
    return (
      position: PositionKeys.midfielder,
      level: TrainingLevels.defaultKey,
    );
  }

  static bool isLegacyLevelOnlyKey(String key) =>
      TrainingLevels.allKeys.contains(key);

  static String legacyStorageKeyForLevel(String levelKey) =>
      'training_progress_$levelKey';
}
