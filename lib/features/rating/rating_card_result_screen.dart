import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_remote_config.dart';
import '../../l10n/app_localizations.dart';
import '../../models/post_model.dart';
import '../../models/rating_assessment_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/admob_service.dart';
import '../shared/widgets/gradient_scaffold.dart';
import 'widgets/animated_rating_card.dart';

class RatingCardResultScreen extends ConsumerStatefulWidget {
  const RatingCardResultScreen({super.key});

  @override
  ConsumerState<RatingCardResultScreen> createState() =>
      _RatingCardResultScreenState();
}

class _RatingCardResultScreenState
    extends ConsumerState<RatingCardResultScreen> {
  RatingAssessment? _card;
  PostModel? _post;
  bool _loading = true;
  bool _publishing = false;
  bool _cardUnlocked = false;
  bool _watchingAd = false;

  @override
  void initState() {
    super.initState();
    AdMobService.syncAdsState();
    _load();
  }

  Future<void> _load() async {
    final uid = ref.read(authServiceProvider).currentUser?.uid;
    if (uid == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    try {
      final card = await ref
          .read(firestoreServiceProvider)
          .publishedRatingAssessment(uid)
          .timeout(const Duration(seconds: 8));
      PostModel? post;
      final postId = card?.postId;
      if (postId != null) {
        post = await ref
            .read(firestoreServiceProvider)
            .getPost(postId)
            .timeout(const Duration(seconds: 8));
      }
      if (!mounted) return;
      final hasCard = card != null && card.cardPhotoUrl != null;
      final skipAd = !AdMobService.isSupported ||
          !AppRemoteConfig.adsEnabled ||
          AppRemoteConfig.appDisabled;
      setState(() {
        _card = card;
        _post = post;
        _loading = false;
        _cardUnlocked = !hasCard || skipAd;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _watchRewardedForCard() async {
    if (_watchingAd || _cardUnlocked) return;
    setState(() => _watchingAd = true);
    final hadAd = AdMobService.isRewardedReady;
    final earned = await AdMobService.showRewardedIfReady();
    if (!mounted) return;
    setState(() {
      _watchingAd = false;
      _cardUnlocked = earned || !hadAd;
    });
  }

  Future<void> _makePublic(RatingAssessment card) async {
    final postId = card.postId;
    if (postId == null || _publishing) return;
    setState(() => _publishing = true);
    try {
      await ref.read(firestoreServiceProvider).publishPost(postId);
      if (!mounted) return;
      context.push('/post/$postId');
    } finally {
      if (mounted) setState(() => _publishing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final card = _card;
    final image = card?.cardPhotoUrl;
    return GradientScaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(l10n.ratingCardTitle),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.accentBright),
            )
          : card == null || image == null
              ? Center(child: Text(l10n.ratingTestPending))
              : !_cardUnlocked
                  ? _RewardedUnlockView(
                      watching: _watchingAd,
                      onWatch: _watchRewardedForCard,
                    )
                  : Stack(
                  fit: StackFit.expand,
                  children: [
                    const RatingCardPitchBackdrop(),
                    SafeArea(
                      child: Column(
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              child: AnimatedRatingCard(imageUrl: image),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                            child: _post != null && !_post!.isPublished
                                ? ElevatedButton.icon(
                                    onPressed: _publishing
                                        ? null
                                        : () => _makePublic(card),
                                    icon: const Icon(Icons.public_rounded),
                                    label: Text(l10n.ratingMakePublic),
                                  )
                                : card.postId != null
                                    ? OutlinedButton(
                                        onPressed: () =>
                                            context.push('/post/${card.postId}'),
                                        child: Text(l10n.ratingCardTitle),
                                      )
                                    : const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }
}

class _RewardedUnlockView extends StatelessWidget {
  const _RewardedUnlockView({
    required this.watching,
    required this.onWatch,
  });

  final bool watching;
  final VoidCallback onWatch;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: AppColors.rankGold.withValues(alpha: 0.18),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.rankGold, width: 1.4),
            ),
            child: const Icon(
              Icons.workspace_premium_rounded,
              color: AppColors.rankGold,
              size: 44,
            ),
          ),
          const SizedBox(height: 22),
          Text(
            l10n.ratingCardRewardedTitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.ratingCardRewardedBody,
            textAlign: TextAlign.center,
            style: const TextStyle(height: 1.5, fontSize: 15),
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: watching ? null : onWatch,
              icon: watching
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.play_circle_outline_rounded),
              label: Text(l10n.ratingCardRewardedWatch),
            ),
          ),
        ],
      ),
    );
  }
}
