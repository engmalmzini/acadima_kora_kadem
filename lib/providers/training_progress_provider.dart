import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/training_progress_keys.dart';
import '../core/utils/training_progress_utils.dart';
import '../models/day_progress_model.dart';
import '../services/local_training_progress_service.dart';
import 'auth_provider.dart';
import 'training_provider.dart';

final localTrainingProgressServiceProvider =
    Provider<LocalTrainingProgressService>((ref) {
  return LocalTrainingProgressService();
});

/// مفتاح التقدم الحالي: مركز + مستوى
final trainingProgressScopeKeyProvider = Provider<String>((ref) {
  final position = ref.watch(positionProvider);
  final level = ref.watch(trainingLevelProvider);
  return TrainingProgressKeys.forPlan(position, level);
});

final localTrainingProgressProvider = StateNotifierProvider.family<
    LocalTrainingProgressNotifier, TrainingProgressMap, String>(
  (ref, scopeKey) {
    final plan = TrainingProgressKeys.parse(scopeKey);
    return LocalTrainingProgressNotifier(
      ref.read(localTrainingProgressServiceProvider),
      plan.position,
      plan.level,
    );
  },
);

class LocalTrainingProgressNotifier extends StateNotifier<TrainingProgressMap> {
  LocalTrainingProgressNotifier(this._local, this._positionKey, this._levelKey)
      : super(TrainingProgressMap.empty) {
    _load();
  }

  final LocalTrainingProgressService _local;
  final String _positionKey;
  final String _levelKey;
  bool _loaded = false;

  Future<void> _load() async {
    state = await _local.load(_positionKey, _levelKey);
    _loaded = true;
  }

  Future<void> _persist() async {
    await _local.save(_positionKey, _levelKey, state);
  }

  void resetState() {
    state = TrainingProgressMap.empty;
    _loaded = true;
  }

  Future<void> markExerciseComplete(
    int dayNumber,
    String exerciseId,
    List<String> allExerciseIds,
  ) async {
    if (!_loaded) await _load();

    final current = state.days[dayNumber];
    final existingIds = current?.completedExerciseIds ?? {};
    if (existingIds.contains(exerciseId)) return;

    final updatedIds = {...existingIds, exerciseId};
    final allDone = allExerciseIds.every(updatedIds.contains);

    final updatedDay = DayProgressModel(
      dayNumber: dayNumber,
      completedExerciseIds: updatedIds,
      completedAt: allDone ? DateTime.now() : current?.completedAt,
    );

    state = TrainingProgressMap(days: {...state.days, dayNumber: updatedDay});
    await _persist();
  }

  Future<void> markExerciseUncomplete(int dayNumber, String exerciseId) async {
    if (!_loaded) await _load();

    final current = state.days[dayNumber];
    if (current == null || !current.completedExerciseIds.contains(exerciseId)) {
      return;
    }

    final updatedIds =
        current.completedExerciseIds.where((id) => id != exerciseId).toSet();

    final updatedDay = DayProgressModel(
      dayNumber: dayNumber,
      completedExerciseIds: updatedIds,
      completedAt: null,
    );

    state = TrainingProgressMap(days: {...state.days, dayNumber: updatedDay});
    await _persist();
  }
}

final firestoreTrainingProgressProvider =
    StreamProvider.family<TrainingProgressMap, String>((ref, scopeKey) {
  final auth = ref.watch(authStateProvider);
  final position = ref.watch(positionProvider);
  final level = ref.watch(trainingLevelProvider);

  return auth.when(
    data: (user) {
      if (user == null) return Stream.value(TrainingProgressMap.empty);
      return ref.read(firestoreServiceProvider).watchTrainingProgress(
            user.uid,
            position,
            level,
          );
    },
    loading: () => Stream.value(TrainingProgressMap.empty),
    error: (_, __) => Stream.value(TrainingProgressMap.empty),
  );
});

final trainingProgressFirestoreMigrationProvider =
    FutureProvider<void>((ref) async {
  final auth = ref.watch(authStateProvider);
  final user = auth.value;
  if (user == null) return;
  final position = ref.watch(positionProvider);
  await ref
      .read(firestoreServiceProvider)
      .migrateLegacyTrainingProgressIfNeeded(user.uid, position);
});

final trainingProgressProvider = Provider<TrainingProgressMap>((ref) {
  ref.watch(trainingProgressFirestoreMigrationProvider);
  final scopeKey = ref.watch(trainingProgressScopeKeyProvider);
  final local = ref.watch(localTrainingProgressProvider(scopeKey));
  final auth = ref.watch(authStateProvider);

  if (auth.isLoading) return local;

  final user = auth.value;
  if (user == null) return local;

  final remoteAsync = ref.watch(firestoreTrainingProgressProvider(scopeKey));
  return remoteAsync.when(
    data: (remote) => mergeTrainingProgress(local, remote),
    loading: () => local,
    error: (_, __) => local,
  );
});

final trainingProgressControllerProvider =
    Provider<TrainingProgressController>((ref) => TrainingProgressController(ref));

class TrainingProgressController {
  TrainingProgressController(this._ref);

  final Ref _ref;

  Future<void> markExerciseComplete({
    required int dayNumber,
    required String exerciseId,
    required List<String> allExerciseIds,
  }) async {
    final position = _ref.read(positionProvider);
    final level = _ref.read(trainingLevelProvider);
    final scopeKey = TrainingProgressKeys.forPlan(position, level);

    await _ref
        .read(localTrainingProgressProvider(scopeKey).notifier)
        .markExerciseComplete(dayNumber, exerciseId, allExerciseIds);

    final user = _ref.read(authStateProvider).value;
    if (user != null) {
      try {
        await _ref.read(firestoreServiceProvider).markExerciseComplete(
              user.uid,
              position,
              level,
              dayNumber,
              exerciseId,
              allExerciseIds,
            );
      } catch (_) {}
    }
  }

  Future<void> markExerciseUncomplete({
    required int dayNumber,
    required String exerciseId,
  }) async {
    final position = _ref.read(positionProvider);
    final level = _ref.read(trainingLevelProvider);
    final scopeKey = TrainingProgressKeys.forPlan(position, level);

    await _ref
        .read(localTrainingProgressProvider(scopeKey).notifier)
        .markExerciseUncomplete(dayNumber, exerciseId);

    final user = _ref.read(authStateProvider).value;
    if (user != null) {
      try {
        await _ref.read(firestoreServiceProvider).markExerciseUncomplete(
              user.uid,
              position,
              level,
              dayNumber,
              exerciseId,
            );
      } catch (_) {}
    }
  }

  Future<void> resetCurrentPlanProgress() async {
    final position = _ref.read(positionProvider);
    final level = _ref.read(trainingLevelProvider);
    final scopeKey = TrainingProgressKeys.forPlan(position, level);
    final local = _ref.read(localTrainingProgressServiceProvider);

    await local.clear(position, level);
    _ref.read(localTrainingProgressProvider(scopeKey).notifier).resetState();

    final user = _ref.read(authStateProvider).value;
    if (user != null) {
      try {
        await _ref.read(firestoreServiceProvider).clearTrainingProgress(
              user.uid,
              position,
              level,
            );
      } catch (_) {}
    }
  }
}
