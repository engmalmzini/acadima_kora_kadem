import 'package:flutter_riverpod/flutter_riverpod.dart';

class ExerciseTimerNotifier extends StateNotifier<int> {
  ExerciseTimerNotifier() : super(0);

  bool _isRunning = false;
  bool _isCompleted = false;

  bool get isRunning => _isRunning;
  bool get isCompleted => _isCompleted;

  void start(int durationSeconds) {
    state = durationSeconds;
    _isRunning = true;
    _isCompleted = false;
  }

  void tick() {
    if (_isRunning && state > 0) {
      state = state - 1;
      if (state == 0) {
        _isRunning = false;
        _isCompleted = true;
      }
    }
  }

  void reset() {
    state = 0;
    _isRunning = false;
    _isCompleted = false;
  }

  void markComplete() {
    _isRunning = false;
    _isCompleted = true;
    state = 0;
  }
}

final exerciseTimerProvider =
    StateNotifierProvider<ExerciseTimerNotifier, int>((ref) {
  return ExerciseTimerNotifier();
});
