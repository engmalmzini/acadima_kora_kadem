import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/training_levels.dart';
import '../../core/constants/training_data.dart';
import '../../core/theme/app_decorations.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/training_provider.dart';
import '../shared/widgets/gradient_scaffold.dart';

class TrainingLevelSelectionScreen extends ConsumerStatefulWidget {
  final bool fromSettings;

  const TrainingLevelSelectionScreen({
    super.key,
    this.fromSettings = false,
  });

  @override
  ConsumerState<TrainingLevelSelectionScreen> createState() =>
      _TrainingLevelSelectionScreenState();
}

class _TrainingLevelSelectionScreenState
    extends ConsumerState<TrainingLevelSelectionScreen> {
  String? _selected;

  @override
  void initState() {
    super.initState();
    if (widget.fromSettings) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() => _selected = ref.read(trainingLevelProvider));
        }
      });
    }
  }

  Future<void> _continue() async {
    if (_selected == null) return;
    await ref.read(trainingLevelProvider.notifier).setLevel(_selected!);

    if (widget.fromSettings) {
      if (mounted) context.pop();
      return;
    }

    if (mounted) context.go('/onboarding');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isSettings = widget.fromSettings;

    return GradientScaffold(
      appBar: AppBar(
        title: Text(
          isSettings ? l10n.trainingLevelSettingsTitle : l10n.trainingLevelTitle,
        ),
        leading: isSettings
            ? IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => context.pop(),
              )
            : null,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: AppDecorations.glassCard(),
              child: Column(
                children: [
                  Text(
                    isSettings ? l10n.changePlanLevel : l10n.choosePlanLevel,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isSettings
                        ? l10n.planLevelDaysIndependent(TrainingData.totalDays)
                        : l10n.planLevelDaysOnboarding(TrainingData.totalDays),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.separated(
                itemCount: TrainingLevels.allKeys.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final key = TrainingLevels.allKeys[index];
                  final isSelected = _selected == key;
                  return _LevelCard(
                    levelKey: key,
                    isSelected: isSelected,
                    onTap: () => setState(() => _selected = key),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _selected == null ? null : _continue,
                child: Text(
                  isSettings ? l10n.saveLevel : l10n.nextChoosePosition,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  final String levelKey;
  final bool isSelected;
  final VoidCallback onTap;

  const _LevelCard({
    required this.levelKey,
    required this.isSelected,
    required this.onTap,
  });

  IconData _iconForLevel() {
    switch (levelKey) {
      case TrainingLevels.intermediateKey:
        return Icons.trending_up_rounded;
      case TrainingLevels.skilledKey:
        return Icons.bolt_rounded;
      case TrainingLevels.professionalKey:
        return Icons.emoji_events_rounded;
      default:
        return Icons.school_rounded;
    }
  }

  int _barsForLevel() {
    switch (levelKey) {
      case TrainingLevels.intermediateKey:
        return 2;
      case TrainingLevels.skilledKey:
        return 3;
      case TrainingLevels.professionalKey:
        return 4;
      default:
        return 1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: isSelected ? AppDecorations.heroGradient : null,
            color: isSelected ? null : AppColors.cardBackground,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isSelected
                  ? AppColors.accentBright
                  : AppColors.surfaceBorder,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.white.withValues(alpha: 0.2)
                      : AppColors.primary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  _iconForLevel(),
                  color: isSelected ? Colors.white : AppColors.accent,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          TrainingLevels.labelFor(levelKey, l10n),
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            color: isSelected
                                ? Colors.white
                                : AppColors.textWhite,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _IntensityBars(
                          count: _barsForLevel(),
                          active: isSelected,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      TrainingLevels.durationHintFor(levelKey, l10n),
                      style: TextStyle(
                        fontSize: 12,
                        color: isSelected
                            ? Colors.white.withValues(alpha: 0.85)
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      TrainingLevels.descriptionFor(levelKey, l10n),
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.35,
                        color: isSelected
                            ? Colors.white.withValues(alpha: 0.88)
                            : AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                const Icon(Icons.check_circle_rounded, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}

class _IntensityBars extends StatelessWidget {
  final int count;
  final bool active;

  const _IntensityBars({required this.count, required this.active});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(4, (i) {
        final filled = i < count;
        return Container(
          width: 6,
          height: 8 + i * 3,
          margin: const EdgeInsets.only(left: 3),
          decoration: BoxDecoration(
            color: filled
                ? (active ? Colors.white : AppColors.accentBright)
                : (active
                    ? Colors.white.withValues(alpha: 0.25)
                    : AppColors.cardElevated),
            borderRadius: BorderRadius.circular(2),
          ),
        );
      }),
    );
  }
}
