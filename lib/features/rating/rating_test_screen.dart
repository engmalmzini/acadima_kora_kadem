import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_info.dart';
import '../../core/constants/rating_test_catalog.dart';
import '../../core/theme/app_decorations.dart';
import '../../core/utils/ad_placement.dart';
import '../../l10n/app_localizations.dart';
import '../../models/rating_assessment_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/rating_provider.dart';
import '../../providers/training_provider.dart';
import '../../services/admob_service.dart';
import '../../services/exercise_video_service.dart';
import '../shared/widgets/gradient_scaffold.dart';
import '../training/widgets/looping_exercise_video.dart';

class RatingTestScreen extends ConsumerStatefulWidget {
  const RatingTestScreen({super.key});

  @override
  ConsumerState<RatingTestScreen> createState() => _RatingTestScreenState();
}

class _RatingTestScreenState extends ConsumerState<RatingTestScreen> {
  int _step = 0;
  final Set<String> _done = {};
  RatingAssessment? _latest;
  bool _loading = true;
  bool _submitting = false;
  bool _showingAd = false;

  @override
  void initState() {
    super.initState();
    _load();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AdMobService.syncAdsState();
      ExerciseVideoService.prefetchCodes(
        RatingTestCatalog.videoCodesFor(ref.read(positionProvider)),
      );
    });
  }

  Future<void> _load() async {
    final uid = ref.read(authServiceProvider).currentUser?.uid;
    if (uid == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    try {
      final latest = await ref
          .read(firestoreServiceProvider)
          .latestRatingAssessment(uid)
          .timeout(const Duration(seconds: 8));
      if (!mounted) return;
      setState(() {
        _latest = latest;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<RatingTestQuestion> get _questions {
    final position = ref.read(positionProvider);
    return RatingTestCatalog.forPosition(position);
  }

  int? get _cooldownDays {
    final latest = _latest;
    if (latest == null) return null;
    final unlock = latest.submittedAt.add(RatingTestCatalog.cooldown);
    final left = unlock.difference(DateTime.now()).inDays + 1;
    if (left <= 0) return null;
    return left;
  }

  bool get _blocked =>
      (_latest?.isOpen ?? false) || _cooldownDays != null;

  Future<void> _submit() async {
    final user = ref.read(currentUserProvider).value;
    final uid = ref.read(authServiceProvider).currentUser?.uid;
    if (user == null || uid == null || _submitting) return;
    if (_done.length < _questions.length) return;

    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(l10n.ratingTestReviewTitle),
        content: Text(l10n.ratingTestReviewBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.ok),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _submitting = true);
    try {
      final now = DateTime.now();
      final assessment = RatingAssessment(
        id: const Uuid().v4(),
        uid: uid,
        displayName: user.displayName,
        username: user.username,
        position: user.position,
        photoUrl: user.photoUrl,
        status: RatingAssessment.submitted,
        weekCode: RatingTestCatalog.weekCode(uid, now),
        submittedAt: now,
      );
      await ref
          .read(firestoreServiceProvider)
          .submitRatingAssessment(assessment)
          .timeout(const Duration(seconds: 15));
      ref.read(localRatingAssessmentProvider.notifier).state = assessment;
      ref.invalidate(latestRatingAssessmentProvider);
      if (!mounted) return;
      setState(() {
        _latest = assessment;
        _submitting = false;
      });
      context.go('/home');
    } catch (_) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.ratingTestSendFailed)),
      );
    }
  }

  Future<void> _goNextQuestion() async {
    if (_showingAd) return;
    final leaving = _step;
    final total = _questions.length;
    if (AdPlacement.shouldShowInterstitialOnRatingQuestion(
      currentIndex: leaving,
      total: total,
    )) {
      setState(() => _showingAd = true);
      await AdMobService.showInterstitialIfReady();
      if (!mounted) return;
      setState(() => _showingAd = false);
    }
    if (!mounted) return;
    setState(() => _step++);
  }

  Future<void> _copyDetails(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.ratingTestCopied)),
    );
  }

  Future<void> _openInstagram(String message) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(l10n.ratingTestIgConfirmTitle),
        content: Text(l10n.ratingTestIgConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.ratingTestIgConfirmButton),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    await Clipboard.setData(ClipboardData(text: message));
    final uri = Uri.parse(AppInfo.instagramDmUrl);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.ratingTestIgCopiedHint)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return GradientScaffold(
      appBar: AppBar(title: Text(l10n.ratingTestTitle)),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.accentBright),
            )
          : _blocked
              ? _StatusView(latest: _latest, daysLeft: _cooldownDays)
              : _step == 0
                  ? _IntroView(onStart: () => setState(() => _step = 1))
                  : _step > _questions.length
                      ? _SendView(
                          submitting: _submitting,
                          onCopy: _copyDetails,
                          onOpenIg: _openInstagram,
                          onSubmit: _submit,
                        )
                      : _QuestionView(
                          question: _questions[_step - 1],
                          index: _step,
                          total: _questions.length,
                          done: _done.contains(_questions[_step - 1].id),
                          onToggle: (v) {
                            setState(() {
                              final id = _questions[_step - 1].id;
                              if (v) {
                                _done.add(id);
                              } else {
                                _done.remove(id);
                              }
                            });
                          },
                          onNext: _done.contains(_questions[_step - 1].id) &&
                                  !_showingAd
                              ? _goNextQuestion
                              : null,
                        ),
    );
  }
}

class _IntroView extends StatefulWidget {
  const _IntroView({required this.onStart});

  final VoidCallback onStart;

  @override
  State<_IntroView> createState() => _IntroViewState();
}

class _IntroViewState extends State<_IntroView> {
  bool _agreed = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: AppDecorations.glassCard(radius: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.ratingTestRulesTitle,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                l10n.ratingTestIntro,
                style: const TextStyle(height: 1.5, fontSize: 15),
              ),
              const SizedBox(height: 14),
              Text(
                l10n.ratingTestRulesBody,
                style: const TextStyle(
                  height: 1.55,
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
          decoration: AppDecorations.glassCard(radius: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                child: Text(
                  l10n.ratingTestTermsTitle,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                child: Text(
                  l10n.ratingTestTermsBody,
                  style: const TextStyle(
                    height: 1.5,
                    fontSize: 13.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              CheckboxListTile(
                value: _agreed,
                onChanged: (v) => setState(() => _agreed = v ?? false),
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: AppColors.accentBright,
                title: Text(
                  l10n.ratingTestTermsAgree,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: _agreed ? widget.onStart : null,
          child: Text(l10n.ratingTestStart),
        ),
      ],
    );
  }
}

class _QuestionView extends StatelessWidget {
  const _QuestionView({
    required this.question,
    required this.index,
    required this.total,
    required this.done,
    required this.onToggle,
    required this.onNext,
  });

  final RatingTestQuestion question;
  final int index;
  final int total;
  final bool done;
  final ValueChanged<bool> onToggle;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          l10n.ratingTestQuestionOf(index, total),
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.ratingStatLabel(question.labelKey),
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w900,
              ),
        ),
        const SizedBox(height: 16),
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: LoopingExerciseVideo(assetPath: question.assetPath),
          ),
        ),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: AppDecorations.glassCard(radius: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.ratingHowToTitle,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.ratingHowTo(question.howToKey),
                style: const TextStyle(
                  height: 1.55,
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SwitchListTile.adaptive(
          value: done,
          onChanged: onToggle,
          title: Text(l10n.ratingTestMarkDone),
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: onNext,
          child: Text(index == total ? l10n.ratingTestFinish : l10n.ratingTestNext),
        ),
      ],
    );
  }
}

class _SendView extends ConsumerWidget {
  const _SendView({
    required this.submitting,
    required this.onCopy,
    required this.onOpenIg,
    required this.onSubmit,
  });

  final bool submitting;
  final Future<void> Function(String text) onCopy;
  final Future<void> Function(String message) onOpenIg;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final user = ref.watch(currentUserProvider).value;
    final uid = ref.watch(authServiceProvider).currentUser?.uid ?? '';
    final code = RatingTestCatalog.weekCode(uid, DateTime.now());
    final name = user?.displayName ?? '';
    final username = user?.username ?? '';
    final message = l10n.ratingTestReadyMessage(
      name: name,
      username: username,
      code: code,
    );

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          l10n.ratingTestSendTitle,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w900,
              ),
        ),
        const SizedBox(height: 10),
        Text(l10n.ratingTestSendBody, style: const TextStyle(height: 1.5)),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: submitting ? null : onSubmit,
          child: submitting
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.ratingTestSubmit),
        ),
        const SizedBox(height: 22),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: AppDecorations.glassCard(radius: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.rankGold.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  l10n.ratingTestIgOptional,
                  style: const TextStyle(
                    color: AppColors.rankGold,
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                l10n.ratingTestIgOptionalHint,
                style: const TextStyle(height: 1.5, fontSize: 14),
              ),
              const SizedBox(height: 14),
              Text(
                message,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  height: 1.6,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                l10n.ratingTestNameMustMatch,
                style: const TextStyle(
                  color: AppColors.rankGold,
                  fontWeight: FontWeight.w700,
                  height: 1.45,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => onCopy(message),
                icon: const Icon(Icons.copy_rounded),
                label: Text(l10n.ratingTestCopyDetails),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => onOpenIg(message),
                icon: const Icon(Icons.camera_alt_outlined),
                label: Text(l10n.ratingTestOpenInstagram),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatusView extends StatelessWidget {
  const _StatusView({required this.latest, required this.daysLeft});

  final RatingAssessment? latest;
  final int? daysLeft;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final published = latest?.isPublished == true;
    final message = latest?.isOpen == true
        ? (latest?.status == RatingAssessment.pendingReview
            ? l10n.ratingCardWaiting
            : l10n.ratingTestPending)
        : daysLeft != null
            ? l10n.ratingTestCooldown(daysLeft!)
            : l10n.ratingTestSubmitted;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: (published ? AppColors.rankGold : AppColors.accentBright)
                  .withValues(alpha: 0.15),
              border: Border.all(
                color: published ? AppColors.rankGold : AppColors.accentBright,
              ),
            ),
            child: Icon(
              published ? Icons.verified_rounded : Icons.hourglass_top_rounded,
              size: 44,
              color: published ? AppColors.rankGold : AppColors.accentBright,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            published ? l10n.ratingCardReady : message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 17,
              height: 1.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 20),
          if (published)
            ElevatedButton(
              onPressed: () => context.push('/rating-card'),
              child: Text(l10n.ratingCardTitle),
            )
          else
            OutlinedButton(
              onPressed: () => context.go('/home'),
              child: Text(l10n.ratingGoHome),
            ),
        ],
      ),
    );
  }
}
