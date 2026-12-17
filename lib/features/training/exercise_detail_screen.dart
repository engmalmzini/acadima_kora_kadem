import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/training_data.dart';
import '../../core/theme/app_decorations.dart';
import '../../core/utils/ad_placement.dart';
import '../../core/utils/helpers.dart';
import '../../l10n/app_localizations.dart';
import '../../models/exercise_model.dart';
import '../../providers/timer_provider.dart';
import '../../providers/training_progress_provider.dart';
import '../../providers/training_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/admob_service.dart';
import '../shared/widgets/admob_native_ad.dart';
import '../shared/widgets/gradient_scaffold.dart';
import 'widgets/day/exercise_timer_ring.dart';
import 'widgets/looping_exercise_video.dart';

class ExerciseDetailScreen extends ConsumerStatefulWidget {
  final int dayNumber;
  final String exerciseId;

  const ExerciseDetailScreen({
    super.key,
    required this.dayNumber,
    required this.exerciseId,
  });

  @override
  ConsumerState<ExerciseDetailScreen> createState() =>
      _ExerciseDetailScreenState();
}

class _ExerciseDetailScreenState extends ConsumerState<ExerciseDetailScreen> {
  bool _sessionReady = false;
  Timer? _tickTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrapSession());
  }

  Future<void> _bootstrapSession() async {
    final exercise = _findExercise();
    if (exercise == null) {
      if (mounted) setState(() => _sessionReady = true);
      return;
    }

    final exerciseIndex = _exerciseIndex();
    if (exerciseIndex >= 0 &&
        AdPlacement.requiresRewardedOnExerciseEntry(
          widget.dayNumber,
          exerciseIndex,
        )) {
      await _offerOptionalRewardedAd();
      if (mounted) {
        await Future<void>.delayed(const Duration(milliseconds: 450));
      }
    }

    if (!mounted) return;
    setState(() => _sessionReady = true);
    _startExerciseSession(exercise);
  }

  /// سياسة AdMob: إعلان المكافأة اختياري. التمرين لا يُحجب إن رفض المستخدم.
  Future<void> _offerOptionalRewardedAd() async {
    if (!mounted) return;
    if (!AdMobService.isSupported) return;

    final l10n = context.l10n;
    final points = Helpers.pointsForRewardedAd();
    final watch = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AppColors.cardBackground,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(l10n.rewardedAdTitle),
          content: Text(l10n.rewardedAdBody(points)),
          actionsAlignment: MainAxisAlignment.spaceBetween,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.rewardedAdSkip),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.rewardedAdWatch),
            ),
          ],
        );
      },
    );

    if (watch != true || !mounted) return;

    final earned = await AdMobService.showRewardedIfReady();
    if (!earned || !mounted) return;

    final uid = ref.read(authServiceProvider).currentUser?.uid;
    if (uid != null) {
      unawaited(
        ref.read(firestoreServiceProvider).addRankPoints(uid, points),
      );
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(l10n.rewardedAdEarned(points)),
      ),
    );
  }

  void _startExerciseSession(ExerciseModel exercise) {
    final position = ref.read(positionProvider);
    final level = ref.read(trainingLevelProvider);
    final progress = ref.read(trainingProgressProvider);
    final day = TrainingData.getDay(widget.dayNumber, position, level);
    final isAlreadyCompleted = progress
        .effectiveCompletedIds(
          widget.dayNumber,
          day.exercises.map((e) => e.id).toList(),
        )
        .contains(widget.exerciseId);
    if (isAlreadyCompleted) {
      ref.read(exerciseTimerProvider.notifier).markComplete();
    } else {
      ref.read(exerciseTimerProvider.notifier).start(exercise.durationSeconds);
      _startAutoTimer();
    }
  }

  int _exerciseIndex() {
    final position = ref.read(positionProvider);
    final level = ref.read(trainingLevelProvider);
    final day = TrainingData.getDay(widget.dayNumber, position, level);
    return day.exercises.indexWhere((e) => e.id == widget.exerciseId);
  }

  @override
  void dispose() {
    _tickTimer?.cancel();
    _tickTimer = null;
    // أوقف التحديثات قبل reset لتفادي markNeedsBuild على عنصر disposed
    try {
      ref.read(exerciseTimerProvider.notifier).reset();
    } catch (_) {}
    super.dispose();
  }

  void _startAutoTimer() {
    _tickTimer?.cancel();
    _tickTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final notifier = ref.read(exerciseTimerProvider.notifier);
      if (notifier.isCompleted) {
        timer.cancel();
        return;
      }
      notifier.tick();
    });
  }

  ExerciseModel? _findExercise() {
    final position = ref.read(positionProvider);
    final level = ref.read(trainingLevelProvider);
    return TrainingData.findExercise(
      widget.dayNumber,
      position,
      widget.exerciseId,
      level,
    );
  }

  Future<void> _completeExercise() async {
    final position = ref.read(positionProvider);
    final level = ref.read(trainingLevelProvider);
    final day = TrainingData.getDay(widget.dayNumber, position, level);
    await ref.read(trainingProgressControllerProvider).markExerciseComplete(
          dayNumber: widget.dayNumber,
          exerciseId: widget.exerciseId,
          allExerciseIds: day.exercises.map((e) => e.id).toList(),
        );
    if (mounted) context.pop();
  }

  Future<void> _skipExercise(ExerciseModel? nextExercise) async {
    if (nextExercise != null) {
      final position = ref.read(positionProvider);
      final level = ref.read(trainingLevelProvider);
      final day = TrainingData.getDay(widget.dayNumber, position, level);
      final nextIndex =
          day.exercises.indexWhere((e) => e.id == nextExercise.id);
      if (nextIndex >= 0 &&
          AdPlacement.shouldShowInterstitialOnExerciseTransition(
            widget.dayNumber,
            nextIndex,
          )) {
        await AdMobService.showInterstitialIfReady();
      }
      if (!mounted) return;
      context.pushReplacement(
        '/exercise/${widget.dayNumber}/${nextExercise.id}',
      );
    } else {
      context.pop();
    }
  }

  void _redoExercise() {
    final exercise = _findExercise();
    if (exercise == null) return;
    ref.read(trainingProgressControllerProvider).markExerciseUncomplete(
          dayNumber: widget.dayNumber,
          exerciseId: widget.exerciseId,
        );
    ref
        .read(exerciseTimerProvider.notifier)
        .start(exercise.durationSeconds);
    _startAutoTimer();
  }

  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  String _exerciseName(ExerciseModel exercise, AppLocalizations l10n) {
    final code = AppLocalizations.videoCodeFromAsset(exercise.videoAsset);
    return code != null ? l10n.exerciseName(code) : exercise.name;
  }

  String _exerciseDescription(ExerciseModel exercise, AppLocalizations l10n) {
    final code = AppLocalizations.videoCodeFromAsset(exercise.videoAsset);
    return code != null ? l10n.exerciseDescription(code) : exercise.description;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final position = ref.watch(positionProvider);
    final level = ref.watch(trainingLevelProvider);
    final exercise = TrainingData.findExercise(
      widget.dayNumber,
      position,
      widget.exerciseId,
      level,
    );

    if (exercise == null) {
      return GradientScaffold(
        appBar: AppBar(title: Text(l10n.exerciseTitle)),
        body: Center(child: Text(l10n.exerciseNotFound)),
      );
    }

    if (!_sessionReady) {
      return GradientScaffold(
        appBar: AppBar(
          title: Text(
            _exerciseName(exercise, l10n),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 15),
          ),
        ),
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.accentBright),
        ),
      );
    }

    final day = TrainingData.getDay(widget.dayNumber, position, level);
    final allExercises = day.exercises;
    final exerciseIndex =
        allExercises.indexWhere((e) => e.id == widget.exerciseId);
    final progressMap = ref.watch(trainingProgressProvider);
    final completedIds = progressMap.effectiveCompletedIds(
      widget.dayNumber,
      allExercises.map((e) => e.id).toList(),
    );

    final remaining = ref.watch(exerciseTimerProvider);
    final timerNotifier = ref.read(exerciseTimerProvider.notifier);
    final isExerciseCompleted = completedIds.contains(widget.exerciseId);
    final isDone =
        isExerciseCompleted || timerNotifier.isCompleted || remaining == 0;

    final nextExercise = exerciseIndex >= 0 && exerciseIndex < allExercises.length - 1
        ? allExercises[exerciseIndex + 1]
        : null;

    return GradientScaffold(
      appBar: AppBar(
        title: Text(
          _exerciseName(exercise, l10n),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 15),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(left: 10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.accent.withValues(alpha: 0.3),
                ),
              ),
              child: Text(
                l10n.dayLabelShort(widget.dayNumber),
                style: const TextStyle(
                  color: AppColors.accent,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
            child: ExerciseDayProgressBar(
              exerciseIndex: exerciseIndex,
              totalExercises: allExercises.length,
              compact: true,
            ),
          ),
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const ColoredBox(color: Colors.black),
                LoopingExerciseVideo(
                  key: ValueKey(exercise.videoAsset),
                  assetPath: exercise.videoAsset,
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: _VideoBadge(
                    label: exercise.muscleGroup == TrainingData.warmupMuscleGroup
                        ? l10n.muscleGroupWarmup
                        : l10n.positionExercisesSection,
                    icon: exercise.muscleGroup == TrainingData.warmupMuscleGroup
                        ? Icons.wb_sunny_rounded
                        : Icons.sports_soccer_rounded,
                  ),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(12, 4, 12, 0),
            child: AdMobNativeAd(),
          ),
          Expanded(
            child: ColoredBox(
              color: Colors.black,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: AppColors.cardBackground,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(20),
                              ),
                              border: Border(
                                top: BorderSide(
                                  color: AppColors.primaryLight.withValues(
                                    alpha: 0.2,
                                  ),
                                ),
                              ),
                            ),
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(
                                10,
                                12,
                                10,
                                MediaQuery.paddingOf(context).bottom + 8,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                    decoration:
                                        AppDecorations.glassCard(radius: 14),
                                    child: Column(
                                      children: [
                                        if (isExerciseCompleted) ...[
                                          Container(
                                            width: double.infinity,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 6,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.success
                                                  .withValues(alpha: 0.15),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              border: Border.all(
                                                color: AppColors.success
                                                    .withValues(alpha: 0.45),
                                              ),
                                            ),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                const Icon(
                                                  Icons.check_circle_rounded,
                                                  color: AppColors.success,
                                                  size: 16,
                                                ),
                                                const SizedBox(width: 6),
                                                Text(
                                                  l10n.exerciseCompleted,
                                                  style: TextStyle(
                                                    color: AppColors.success,
                                                    fontWeight: FontWeight.w800,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                        ],
                                        Text(
                                          _exerciseName(exercise, l10n),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 15,
                                          ),
                                          textAlign: TextAlign.center,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 8),
                                        Wrap(
                                          alignment: WrapAlignment.center,
                                          spacing: 6,
                                          runSpacing: 4,
                                          children: [
                                            _InfoChip(
                                              icon: Icons.fitness_center_rounded,
                                              label: Helpers.formatSetsReps(
                                                exercise.sets,
                                                exercise.reps,
                                                l10n,
                                              ),
                                            ),
                                            _InfoChip(
                                              icon: Icons.timer_outlined,
                                              label: Helpers.formatDuration(
                                                exercise.durationSeconds,
                                                l10n,
                                              ),
                                            ),
                                            _InfoChip(
                                              icon: Icons.speed_rounded,
                                              label: l10n.difficultyLabel(
                                                exercise.difficulty,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          _exerciseDescription(exercise, l10n),
                                          style: TextStyle(
                                            color: AppColors.textSecondary,
                                            fontSize: 11,
                                            height: 1.4,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Center(
                                    child: ExerciseTimerRing(
                                      remainingSeconds: remaining,
                                      totalSeconds: exercise.durationSeconds,
                                      timeLabel: _formatTime(remaining),
                                      size: isExerciseCompleted ? 96 : 104,
                                      fixedLabelSizes: true,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    isExerciseCompleted
                                        ? l10n.canRedoExercise
                                        : isDone
                                            ? l10n.timerEndedConfirm
                                            : l10n.followVideoTimer,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 10,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  SizedBox(
                                    height: 50,
                                    width: double.infinity,
                                    child: OutlinedButton.icon(
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: AppColors.accent,
                                        side: BorderSide(
                                          color: AppColors.accent.withValues(
                                            alpha: 0.6,
                                          ),
                                          width: 1.5,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(14),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                        ),
                                      ),
                                      onPressed: () =>
                                          _skipExercise(nextExercise),
                                      icon: const Icon(
                                        Icons.skip_next_rounded,
                                        size: 20,
                                      ),
                                      label: Text(
                                        nextExercise != null
                                            ? l10n.skipToNext
                                            : l10n.skipBackToList,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  SizedBox(
                                    height: 50,
                                    width: double.infinity,
                                    child: ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: isExerciseCompleted
                                            ? AppColors.cardElevated
                                            : isDone
                                                ? AppColors.success
                                                : AppColors.primary,
                                        foregroundColor: isExerciseCompleted
                                            ? AppColors.accent
                                            : AppColors.textWhite,
                                        elevation: isExerciseCompleted
                                            ? 0
                                            : isDone
                                                ? 0
                                                : 3,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          side: isExerciseCompleted
                                              ? BorderSide(
                                                  color: AppColors.accent
                                                      .withValues(alpha: 0.5),
                                                  width: 1.5,
                                                )
                                              : BorderSide.none,
                                        ),
                                      ),
                                      onPressed: isExerciseCompleted
                                          ? _redoExercise
                                          : _completeExercise,
                                      icon: Icon(
                                        isExerciseCompleted
                                            ? Icons.replay_rounded
                                            : isDone
                                                ? Icons.check_circle_rounded
                                                : Icons.done_rounded,
                                        size: 20,
                                      ),
                                      label: Text(
                                        isExerciseCompleted
                                            ? l10n.redoExercise
                                            : isDone
                                                ? l10n.exerciseDoneCheck
                                                : l10n.exerciseFinishedCheck,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VideoBadge extends StatelessWidget {
  final String label;
  final IconData icon;

  const _VideoBadge({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.accentBright, size: 12),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppColors.primaryLight.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.accent),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
