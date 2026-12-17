import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/position_keys.dart';
import '../../core/constants/position_quiz_data.dart';
import '../../core/theme/app_decorations.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/training_provider.dart';
import '../shared/widgets/gradient_scaffold.dart';
import '../shared/widgets/position_icon.dart';

class PositionQuizScreen extends ConsumerStatefulWidget {
  final bool fromSettings;

  const PositionQuizScreen({
    super.key,
    this.fromSettings = false,
  });

  @override
  ConsumerState<PositionQuizScreen> createState() =>
      _PositionQuizScreenState();
}

class _PositionQuizScreenState extends ConsumerState<PositionQuizScreen> {
  int _questionIndex = 0;
  bool _showResult = false;
  String? _resultPosition;
  final Map<String, int> _scores = {
    for (final p in PositionKeys.all) p: 0,
  };

  void _selectOption(PositionQuizOption option) {
    for (final entry in option.scores.entries) {
      _scores[entry.key] = (_scores[entry.key] ?? 0) + entry.value;
    }

    if (_questionIndex >= PositionQuizData.questions.length - 1) {
      _resultPosition = PositionQuizData.calculateBestPosition(_scores);
      setState(() => _showResult = true);
      return;
    }

    setState(() => _questionIndex++);
  }

  Future<void> _applyResult() async {
    final position = _resultPosition;
    if (position == null) return;

    await ref.read(positionProvider.notifier).setPosition(position);

    if (widget.fromSettings) {
      if (mounted) context.pop();
      return;
    }

    await ref.read(onboardingCompleteProvider.notifier).complete();
    if (mounted) context.go('/home');
  }

  void _goToManualSelection() {
    if (widget.fromSettings) {
      context.pop();
      context.push('/onboarding?from=settings');
      return;
    }
    context.go('/onboarding');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isSettings = widget.fromSettings;

    return GradientScaffold(
      appBar: AppBar(
        title: Text(
          _showResult ? l10n.quizResultTitle : l10n.quizScreenTitle,
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: _showResult
            ? _ResultView(
                position: _resultPosition!,
                onApply: _applyResult,
                onManual: _goToManualSelection,
                isSettings: isSettings,
              )
            : _QuestionView(
                question: PositionQuizData.questions[_questionIndex],
                questionIndex: _questionIndex,
                totalQuestions: PositionQuizData.questions.length,
                onSelect: _selectOption,
              ),
      ),
    );
  }
}

class _QuestionView extends StatelessWidget {
  final PositionQuizQuestion question;
  final int questionIndex;
  final int totalQuestions;
  final void Function(PositionQuizOption) onSelect;

  const _QuestionView({
    required this.question,
    required this.questionIndex,
    required this.totalQuestions,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final progress = (questionIndex + 1) / totalQuestions;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor: AppColors.cardElevated,
                  color: AppColors.accentBright,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '${questionIndex + 1}/$totalQuestions',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: AppColors.accent,
                fontSize: 13,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: AppDecorations.glassCard(),
          child: Column(
            children: [
              Text(
                l10n.quizQuestion(question.questionIndex),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.quizSubtitle(question.questionIndex),
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ListView.separated(
            itemCount: question.options.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final option = question.options[index];
              return Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => onSelect(option),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.surfaceBorder.withValues(alpha: 0.7),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text(
                              '${index + 1}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: AppColors.accent,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            l10n.quizOption(
                              question.questionIndex,
                              option.optionIndex,
                            ),
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              height: 1.35,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_left_rounded,
                          color: AppColors.textMuted,
                          size: 22,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ResultView extends StatelessWidget {
  final String position;
  final VoidCallback onApply;
  final VoidCallback onManual;
  final bool isSettings;

  const _ResultView({
    required this.position,
    required this.onApply,
    required this.onManual,
    required this.isSettings,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      children: [
        const Spacer(),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: AppDecorations.heroCard,
          child: Column(
            children: [
              PositionIcon(positionKey: position, size: 80),
              const SizedBox(height: 12),
              Text(
                l10n.quizYourPosition,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.positionLabel(position),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 24,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                PositionQuizData.descriptionFor(position, l10n),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: onApply,
            child: Text(
              isSettings ? l10n.quizApplySettings : l10n.quizApplyOnboarding,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.accent,
              side: BorderSide(
                color: AppColors.accent.withValues(alpha: 0.5),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: onManual,
            child: Text(
              l10n.quizChooseManual,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}
