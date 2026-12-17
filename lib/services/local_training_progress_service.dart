import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/position_keys.dart';
import '../core/constants/training_levels.dart';
import '../core/constants/training_progress_keys.dart';
import '../models/day_progress_model.dart';

class LocalTrainingProgressService {
  static const _positionMigrationFlag = 'training_progress_position_migration_v1';

  static String storageKeyFor(String positionKey, String levelKey) =>
      'training_progress_${TrainingProgressKeys.forPlan(positionKey, levelKey)}';

  Future<TrainingProgressMap> load(String positionKey, String levelKey) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(storageKeyFor(positionKey, levelKey));
    if (raw == null) return TrainingProgressMap.empty;

    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final days = <int, DayProgressModel>{};
      for (final entry in decoded.entries) {
        final dayNumber = int.tryParse(entry.key);
        if (dayNumber == null) continue;
        final data = entry.value as Map<String, dynamic>;
        data['dayNumber'] = dayNumber;
        days[dayNumber] = DayProgressModel.fromJson(data);
      }
      return TrainingProgressMap(days: days);
    } catch (_) {
      return TrainingProgressMap.empty;
    }
  }

  Future<void> save(
    String positionKey,
    String levelKey,
    TrainingProgressMap progress,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = <String, dynamic>{};
    for (final entry in progress.days.entries) {
      encoded['${entry.key}'] = entry.value.toJson();
    }
    await prefs.setString(
      storageKeyFor(positionKey, levelKey),
      jsonEncode(encoded),
    );
  }

  Future<void> clear(String positionKey, String levelKey) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(storageKeyFor(positionKey, levelKey));
  }

  /// ترحيل التقدم القديم (قبل المستويات) إلى مستوى المبتدئ
  Future<void> migrateLegacyProgressIfNeeded() async {
    final prefs = await SharedPreferences.getInstance();
    const legacyKey = 'local_training_progress';
    final legacy = prefs.getString(legacyKey);
    if (legacy == null) return;

    final targetKey = storageKeyFor(
      PositionKeys.midfielder,
      TrainingLevels.beginnerKey,
    );
    if (prefs.containsKey(targetKey)) {
      await prefs.remove(legacyKey);
      return;
    }

    await prefs.setString(targetKey, legacy);
    await prefs.remove(legacyKey);
  }

  /// ترحيل مفاتيح التقدم القديمة (حسب المستوى فقط) إلى مركز + مستوى
  Future<void> migrateToPositionScopedProgress(String currentPosition) async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_positionMigrationFlag) == true) return;

    final position = PositionKeys.normalize(currentPosition);
    for (final level in TrainingLevels.allKeys) {
      final legacyKey = TrainingProgressKeys.legacyStorageKeyForLevel(level);
      final newKey = storageKeyFor(position, level);
      final legacyData = prefs.getString(legacyKey);
      if (legacyData != null && !prefs.containsKey(newKey)) {
        await prefs.setString(newKey, legacyData);
      }
      await prefs.remove(legacyKey);
    }

    await prefs.setBool(_positionMigrationFlag, true);
  }
}
