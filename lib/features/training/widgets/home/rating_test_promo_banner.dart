import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../providers/auth_provider.dart';
import '../../../../providers/rating_provider.dart';

class RatingTestPromoBanner extends ConsumerStatefulWidget {
  const RatingTestPromoBanner({super.key});

  @override
  ConsumerState<RatingTestPromoBanner> createState() =>
      _RatingTestPromoBannerState();
}

class _RatingTestPromoBannerState extends ConsumerState<RatingTestPromoBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  void _open(RatingHomeKind kind) {
    if (kind == RatingHomeKind.result) {
      context.push('/rating-card');
      return;
    }
    context.push('/rating-test');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final user = ref.watch(currentUserProvider).valueOrNull;
    final uid = ref.watch(authStateProvider).value?.uid;
    var latest = ref.watch(localRatingAssessmentProvider);
    if (uid == null) {
      latest = null;
    } else {
      latest ??= ref.watch(latestRatingAssessmentProvider).valueOrNull;
    }
    final kind = ratingHomeKind(user: user, latest: latest);
    final pending = kind == RatingHomeKind.pending;
    final showResult = kind == RatingHomeKind.result;

    final title = showResult
        ? l10n.ratingAdResultTitle
        : pending
            ? l10n.ratingAdSubmittedTitle
            : l10n.ratingAdTitle;
    final cta = showResult
        ? l10n.ratingAdResultCta
        : pending
            ? l10n.ratingAdSubmittedCta
            : l10n.ratingAdCta;
    final badge = showResult
        ? l10n.ratingAdResultBadge
        : pending
            ? l10n.ratingAdSubmittedBadge
            : l10n.ratingAdBadge;
    final glowColor = pending ? AppColors.accentBright : AppColors.rankGold;
    final colors = pending
        ? const [
            Color(0xFF082F49),
            Color(0xFF0E4A6E),
            Color(0xFF38BDF8),
          ]
        : const [
            Color(0xFFE3B341),
            Color(0xFF7A5A12),
            Color(0xFF2A1E08),
          ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (context, child) {
          final glow = 0.22 + (_pulse.value * 0.2);
          return DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: glowColor.withValues(alpha: glow),
                  blurRadius: 16,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: child,
          );
        },
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _open(kind),
            borderRadius: BorderRadius.circular(16),
            child: Ink(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  begin: Alignment.centerRight,
                  end: Alignment.centerLeft,
                  colors: colors,
                ),
                border: Border.all(color: glowColor, width: 1.2),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: glowColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        showResult
                            ? Icons.verified_rounded
                            : pending
                                ? Icons.hourglass_top_rounded
                                : Icons.military_tech_rounded,
                        color: pending
                            ? const Color(0xFF082F49)
                            : const Color(0xFF1A1408),
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            badge,
                            style: TextStyle(
                              color: pending
                                  ? Colors.white.withValues(alpha: 0.9)
                                  : AppColors.rankGold.withValues(alpha: 0.95),
                              fontWeight: FontWeight.w800,
                              fontSize: 10,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 13.5,
                              height: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: glowColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        cta,
                        style: TextStyle(
                          color: pending
                              ? const Color(0xFF082F49)
                              : const Color(0xFF1A1408),
                          fontWeight: FontWeight.w900,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
