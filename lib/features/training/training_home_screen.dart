import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/training_data.dart';
import '../../core/utils/training_progress_utils.dart';
import '../../core/constants/training_levels.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/auth_provider.dart';
import '../../providers/training_progress_provider.dart';
import '../../providers/training_provider.dart';
import '../shared/widgets/gradient_scaffold.dart';
import 'widgets/home/exercise_preview_list.dart';
import 'widgets/home/home_header.dart';
import 'widgets/home/motivation_banner.dart';
import 'widgets/home/progress_overview_card.dart';
import 'widgets/home/rating_test_promo_banner.dart';
import 'widgets/home/today_training_hero.dart';
import 'widgets/home/training_calendar_grid.dart';

class TrainingHomeScreen extends ConsumerWidget {
  const TrainingHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final user = ref.watch(currentUserProvider);
    final completedDays = ref.watch(completedDaysProvider);
    final currentDay = ref.watch(currentDayProvider);
    final position = ref.watch(positionProvider);
    final level = ref.watch(trainingLevelProvider);
    final progressMap = ref.watch(trainingProgressProvider);

    final displayName = user.when(
      data: (u) => u?.displayName ?? l10n.player,
      loading: () => l10n.player,
      error: (_, __) => l10n.player,
    );

    final dayData = TrainingData.getDay(currentDay, position, level);
    final totalExercises = dayData.exercises.length;
    final todayCompletedCount = completedCountForDay(
      progressMap,
      currentDay,
      dayData.exercises.map((e) => e.id).toList(),
    );
    final dayCredits = totalDayCredits(progressMap, position, level);
    final progress = calculatePlanProgress(progressMap, position, level);
    final isTodayDone = progressMap.isDayFullyComplete(
      currentDay,
      totalExercises,
    );
    final isTodayHalfDone = isDayHalfOrMoreDone(
      progressMap,
      currentDay,
      dayData.exercises.map((e) => e.id).toList(),
    );

    return GradientScaffold(
      nested: true,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HomeHeader(
                    displayName: displayName,
                    position: position,
                    levelLabel: TrainingLevels.labelFor(level, l10n),
                    currentDay: currentDay,
                  ),
                  const SizedBox(height: 12),
                  const RatingTestPromoBanner(),
                  const SizedBox(height: 14),
                  ProgressOverviewCard(
                    completedDayCredits: dayCredits,
                    totalDays: TrainingData.totalDays,
                    progress: progress,
                  ),
                  const SizedBox(height: 20),
                  TodayTrainingHero(
                    dayData: dayData,
                    currentDay: currentDay,
                    isCompleted: isTodayDone,
                    completedCount: todayCompletedCount,
                    totalExercises: totalExercises,
                    showCompletePrompt:
                        isTodayHalfDone && !isTodayDone,
                    onStart: () => context.push('/training/$currentDay'),
                  ),
                  const SizedBox(height: 24),
                  ExercisePreviewList(
                    exercises: dayData.exercises,
                    dayNumber: currentDay,
                    completedExerciseIds: progressMap.effectiveCompletedIds(
                      currentDay,
                      dayData.exercises.map((e) => e.id).toList(),
                    ),
                  ),
                  const SizedBox(height: 28),
                  TrainingCalendarGrid(
                    currentDay: currentDay,
                    completedDays: completedDays,
                    totalDays: TrainingData.totalDays,
                  ),
                  const SizedBox(height: 20),
                  MotivationBanner(currentDay: currentDay),
                  const SizedBox(height: 24),
                ],
              ),
          ),
        ],
      ),
    );
  }
}
