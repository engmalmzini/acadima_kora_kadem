import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/position_keys.dart';
import '../core/constants/training_levels.dart';
import '../core/constants/training_data.dart';
import '../models/day_progress_model.dart';
import '../models/training_day_model.dart';
import 'training_progress_provider.dart';

final trainingLevelProvider =
    StateNotifierProvider<TrainingLevelNotifier, String>((ref) {
  return TrainingLevelNotifier();
});

class TrainingLevelNotifier extends StateNotifier<String> {
  TrainingLevelNotifier() : super(TrainingLevels.defaultKey) {
    _load();
  }

  TrainingLevelNotifier.preloaded(String levelKey) : super(levelKey) {
    _loaded = true;
  }

  static const storageKey = 'training_level';
  bool _loaded = false;

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(storageKey);
    if (saved != null && TrainingLevels.allKeys.contains(saved)) {
      state = saved;
    }
    _loaded = true;
  }

  Future<void> ensureLoaded() async {
    if (!_loaded) await _load();
  }

  Future<void> setLevel(String levelKey) async {
    state = levelKey;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(storageKey, levelKey);
    _loaded = true;
  }

  Future<void> reset() async {
    state = TrainingLevels.defaultKey;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(storageKey);
    _loaded = true;
  }
}

final positionProvider = StateNotifierProvider<PositionNotifier, String>((ref) {
  return PositionNotifier();
});

class PositionNotifier extends StateNotifier<String> {
  PositionNotifier() : super(PositionKeys.midfielder) {
    _load();
  }

  PositionNotifier.preloaded(String position) : super(PositionKeys.normalize(position)) {
    _loaded = true;
  }

  static const storageKey = 'user_position';
  bool _loaded = false;

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(storageKey);
    if (saved != null) {
      state = PositionKeys.normalize(saved);
    }
    _loaded = true;
  }

  Future<void> ensureLoaded() async {
    if (!_loaded) await _load();
  }

  Future<void> setPosition(String position) async {
    state = PositionKeys.normalize(position);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(storageKey, state);
    _loaded = true;
  }

  Future<void> reset() async {
    state = PositionKeys.midfielder;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(storageKey);
    _loaded = true;
  }
}

final onboardingCompleteProvider =
    StateNotifierProvider<OnboardingNotifier, bool>((ref) {
  return OnboardingNotifier();
});

class OnboardingNotifier extends StateNotifier<bool> {
  OnboardingNotifier() : super(false) {
    _load();
  }

  OnboardingNotifier.preloaded(bool completed) : super(completed) {
    _loaded = true;
  }

  static const storageKey = 'onboarding_complete';
  bool _loaded = false;

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool(storageKey) ?? false;
    _loaded = true;
  }

  Future<void> ensureLoaded() async {
    if (!_loaded) await _load();
  }

  Future<void> complete() async {
    state = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(storageKey, true);
    _loaded = true;
  }

  Future<void> reset() async {
    state = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(storageKey);
    _loaded = true;
  }
}

final completedDaysProvider = Provider<List<int>>((ref) {
  final progress = ref.watch(trainingProgressProvider);
  final position = ref.watch(positionProvider);
  final level = ref.watch(trainingLevelProvider);
  final days = <int>[];
  for (var day = 1; day <= TrainingData.totalDays; day++) {
    final exercises = TrainingData.getDay(day, position, level).exercises;
    if (progress.isDayFullyComplete(day, exercises.length)) {
      days.add(day);
    }
  }
  return days;
});

final trainingDaysProvider = Provider<List<TrainingDayModel>>((ref) {
  final position = ref.watch(positionProvider);
  final level = ref.watch(trainingLevelProvider);
  return TrainingData.allDaysForPosition(position, level);
});

final currentDayProvider = Provider<int>((ref) {
  final progress = ref.watch(trainingProgressProvider);
  final position = ref.watch(positionProvider);
  final level = ref.watch(trainingLevelProvider);

  for (var day = 1; day <= TrainingData.totalDays; day++) {
    final exercises = TrainingData.getDay(day, position, level).exercises;
    if (!progress.isDayFullyComplete(day, exercises.length)) {
      return day;
    }
  }
  return TrainingData.totalDays;
});
