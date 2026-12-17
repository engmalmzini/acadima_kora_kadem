import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/training_data.dart';
import '../../l10n/app_localizations.dart';
import '../../models/day_progress_model.dart';
import '../../models/exercise_model.dart';
import '../../providers/training_progress_provider.dart';
import '../../providers/training_provider.dart';
import '../shared/widgets/gradient_scaffold.dart';
import 'widgets/day/day_progress_ring.dart';
import 'widgets/day/exercise_timeline_card.dart';

class TrainingDayScreen extends ConsumerStatefulWidget {
  final int dayNumber;

  const TrainingDayScreen({super.key, required this.dayNumber});

  @override
  ConsumerState<TrainingDayScreen> createState() => _TrainingDayScreenState();
}

class _TrainingDayScreenState extends ConsumerState<TrainingDayScreen> {
  bool _celebrationShown = false;

  void _showCompletionDialog() {
    final l10n = context.l10n;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(l10n.dayCompleteTitle),
        content: Text(l10n.dayCompleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.ok),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.go('/community');
            },
            child: Text(l10n.shareInCommunity),
          ),
        ],
      ),
    );
  }

  List<ExerciseModel> _warmups(List<ExerciseModel> all) =>
      all.where((e) => e.muscleGroup == TrainingData.warmupMuscleGroup).toList();

  List<ExerciseModel> _positionExercises(List<ExerciseModel> all) =>
      all.where((e) => e.muscleGroup != TrainingData.warmupMuscleGroup).toList();

  int? _nextExerciseIndex(
    List<ExerciseModel> exercises,
    Set<String> completed,
  ) {
    for (var i = 0; i < exercises.length; i++) {
      if (!completed.contains(exercises[i].id)) return i;
    }
    return null;
  }

  Widget _buildTimelineList(
    List<ExerciseModel> exercises,
    Set<String> completed,
    int globalOffset,
    List<ExerciseModel> allExercises,
  ) {
    final nextGlobalIndex = _nextExerciseIndex(allExercises, completed);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: List.generate(exercises.length, (i) {
          final exercise = exercises[i];
          final globalIndex = globalOffset + i;
          final isDone = completed.contains(exercise.id);
          final isNext = nextGlobalIndex == globalIndex;

          return ExerciseTimelineCard(
            exercise: exercise,
            index: globalIndex,
            totalCount: allExercises.length,
            isDone: isDone,
            isNext: isNext,
            isLast: i == exercises.length - 1,
            onTap: () => context.push(
              '/exercise/${widget.dayNumber}/${exercise.id}',
            ),
          );
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final position = ref.watch(positionProvider);
    final level = ref.watch(trainingLevelProvider);
    final day = TrainingData.getDay(widget.dayNumber, position, level);
    final exercises = day.exercises;
    final progressMap = ref.watch(trainingProgressProvider);
    final completedIds = progressMap.effectiveCompletedIds(
      widget.dayNumber,
      exercises.map((e) => e.id).toList(),
    );
    final completedCount =
        exercises.where((e) => completedIds.contains(e.id)).length;
    final allDone = progressMap.isDayFullyComplete(
      widget.dayNumber,
      exercises.length,
    );
    final warmups = _warmups(exercises);
    final positionExercises = _positionExercises(exercises);

    ref.listen(trainingProgressProvider, (previous, next) {
      final wasAllDone = previous != null &&
          previous.isDayFullyComplete(widget.dayNumber, exercises.length);
      final nowAllDone = next.isDayFullyComplete(
        widget.dayNumber,
        exercises.length,
      );
      if (nowAllDone && !wasAllDone && !_celebrationShown) {
        _celebrationShown = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _showCompletionDialog();
        });
      }
    });

    return GradientScaffold(
      appBar: AppBar(
        title: Text(l10n.dayTrainingAppBar(widget.dayNumber)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: DayProgressHeader(
                    dayNumber: widget.dayNumber,
                    completedCount: completedCount,
                    totalCount: exercises.length,
                    durationMinutes: day.totalDurationMinutes,
                  ),
                ),
                if (warmups.isNotEmpty) ...[
                  SliverToBoxAdapter(
                    child: ExerciseSectionTitle(
                      title: l10n.warmupSection,
                      subtitle: l10n.warmupSubtitle,
                      icon: Icons.wb_sunny_rounded,
                      count: warmups.length,
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: _buildTimelineList(
                      warmups,
                      completedIds,
                      0,
                      exercises,
                    ),
                  ),
                ],
                if (positionExercises.isNotEmpty) ...[
                  SliverToBoxAdapter(
                    child: ExerciseSectionTitle(
                      title: l10n.positionExercisesSection,
                      subtitle: l10n.positionExercisesSubtitle,
                      icon: Icons.sports_soccer_rounded,
                      count: positionExercises.length,
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: _buildTimelineList(
                      positionExercises,
                      completedIds,
                      warmups.length,
                      exercises,
                    ),
                  ),
                ],
                const SliverToBoxAdapter(child: SizedBox(height: 16)),
              ],
            ),
          ),
          _BottomActionBar(
            allDone: allDone,
            completedCount: completedCount,
            totalCount: exercises.length,
          ),
        ],
      ),
    );
  }
}

class _BottomActionBar extends StatelessWidget {
  final bool allDone;
  final int completedCount;
  final int totalCount;

  const _BottomActionBar({
    required this.allDone,
    required this.completedCount,
    required this.totalCount,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        MediaQuery.paddingOf(context).bottom + 12,
      ),
      decoration: BoxDecoration(
        color: AppColors.cardBackground.withValues(alpha: 0.95),
        border: Border(
          top: BorderSide(
            color: AppColors.primaryLight.withValues(alpha: 0.15),
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: totalCount > 0 ? completedCount / totalCount : 0,
                    minHeight: 6,
                    backgroundColor: AppColors.cardElevated,
                    color: allDone
                        ? AppColors.success
                        : AppColors.accentBright,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '$completedCount/$totalCount',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppColors.accentBright,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (allDone)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.success,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  l10n.dayAutoComplete,
                  style: TextStyle(
                    color: AppColors.success,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ],
            )
          else if (completedCount >= totalCount / 2)
            Text(
              l10n.halfDayRemaining,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.rankGold,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            )
          else
            Text(
              l10n.completeExercisesToFinish,
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 12,
              ),
            ),
        ],
      ),
    );
  }
}
