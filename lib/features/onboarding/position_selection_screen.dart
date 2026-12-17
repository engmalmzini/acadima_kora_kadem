import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/position_keys.dart';
import '../../core/theme/app_decorations.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/training_provider.dart';
import '../shared/widgets/gradient_scaffold.dart';
import '../shared/widgets/position_icon.dart';

class PositionSelectionScreen extends ConsumerStatefulWidget {
  final bool fromSettings;

  const PositionSelectionScreen({
    super.key,
    this.fromSettings = false,
  });

  @override
  ConsumerState<PositionSelectionScreen> createState() =>
      _PositionSelectionScreenState();
}

class _PositionSelectionScreenState
    extends ConsumerState<PositionSelectionScreen> {
  String? _selected;

  @override
  void initState() {
    super.initState();
    if (widget.fromSettings) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() => _selected = ref.read(positionProvider));
        }
      });
    }
  }

  Future<void> _savePosition() async {
    if (_selected == null) return;

    await ref.read(positionProvider.notifier).setPosition(_selected!);

    if (widget.fromSettings) {
      if (mounted) context.pop();
      return;
    }

    await ref.read(onboardingCompleteProvider.notifier).complete();
    if (mounted) context.go('/home');
  }

  void _openQuiz() {
    final query = widget.fromSettings ? '?from=settings' : '';
    context.push('/position-quiz$query');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isSettings = widget.fromSettings;

    return GradientScaffold(
      appBar: AppBar(
        title: Text(
          isSettings ? l10n.changePositionTitle : l10n.welcomeTitle,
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
                    isSettings
                        ? l10n.chooseNewPosition
                        : l10n.choosePositionOnboarding,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isSettings
                        ? l10n.positionUpdateHint
                        : l10n.positionCustomizeHint,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                children: PositionKeys.all.map((positionKey) {
                  final isSelected = _selected == positionKey;
                  return GestureDetector(
                    onTap: () => setState(() => _selected = positionKey),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        gradient: isSelected
                            ? AppDecorations.heroGradient
                            : null,
                        color: isSelected ? null : AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.accentBright
                              : AppColors.surfaceBorder,
                          width: isSelected ? 2 : 1,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: AppColors.primary.withValues(
                                    alpha: 0.35,
                                  ),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ]
                            : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          PositionIcon(positionKey: positionKey, size: 64),
                          const SizedBox(height: 12),
                          Text(
                            l10n.positionLabel(positionKey),
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: isSelected
                                  ? AppColors.textWhite
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.accentBright,
                  side: BorderSide(
                    color: AppColors.accent.withValues(alpha: 0.55),
                    width: 1.5,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: _openQuiz,
                icon: const Icon(Icons.psychology_alt_rounded, size: 22),
                label: Text(
                  l10n.takePositionQuiz,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
            if (!isSettings) ...[
              const SizedBox(height: 8),
              Text(
                l10n.positionQuizHint,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 11,
                  height: 1.4,
                ),
              ),
            ],
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _selected == null ? null : _savePosition,
                child: Text(
                  isSettings ? l10n.savePosition : l10n.savePositionAndStart,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
