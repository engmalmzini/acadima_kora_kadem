import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/rating_test_catalog.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../models/user_model.dart';
import '../../shared/widgets/guest_badge_widget.dart';
import '../../shared/widgets/position_icon.dart';

class ProfileHeroHeader extends StatelessWidget {
  final UserModel user;

  const ProfileHeroHeader({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          height: 160,
          decoration: BoxDecoration(
            gradient: AppDecorations.heroGradient,
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(28),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.3),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                top: -30,
                right: -20,
                child: _decorCircle(100),
              ),
              Positioned(
                bottom: 20,
                left: -30,
                child: _decorCircle(70),
              ),
              Positioned(
                top: 16,
                left: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.military_tech_rounded,
                        color: AppColors.rankGold,
                        size: 14,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        l10n.displayRank(user.rank, points: user.rankPoints),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 110),
          child: Center(
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.accent, width: 3),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.4),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: _CyclingProfileAvatar(user: user),
                ),
                const SizedBox(height: 14),
                Text(
                  user.displayName,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                ),
                if (user.isGuest) ...[
                  const SizedBox(height: 6),
                  const GuestBadgeWidget(),
                ],
                const SizedBox(height: 4),
                Text(
                  '@${user.username}',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _positionBadge(user.position, l10n.displayPosition(user.position)),
                    const SizedBox(width: 8),
                    _badge(
                      Icons.email_outlined,
                      _maskEmail(user.email),
                      AppColors.primaryLight,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _decorCircle(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.12),
          width: 2,
        ),
      ),
    );
  }

  Widget _positionBadge(String positionKey, String text) {
    final style = PositionIconStyle.forKey(positionKey);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.cardBackground.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: style.gradientColors.last.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(style.icon, size: 14, color: style.gradientColors.last),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _badge(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.cardBackground.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  String _maskEmail(String email) {
    final parts = email.split('@');
    if (parts.length != 2) return email;
    final name = parts[0];
    if (name.length <= 2) return email;
    return '${name.substring(0, 2)}***@${parts[1]}';
  }
}

class _CyclingProfileAvatar extends StatefulWidget {
  const _CyclingProfileAvatar({required this.user});

  final UserModel user;

  @override
  State<_CyclingProfileAvatar> createState() => _CyclingProfileAvatarState();
}

class _CyclingProfileAvatarState extends State<_CyclingProfileAvatar> {
  bool _showCard = false;
  bool _alive = true;

  List<String> get _urls {
    final photo = widget.user.photoUrl?.trim();
    final card = widget.user.ratingCardUrl?.trim();
    final urls = <String>[];
    if (photo != null && photo.isNotEmpty) urls.add(photo);
    if (card != null && card.isNotEmpty && card != photo) urls.add(card);
    return urls;
  }

  @override
  void initState() {
    super.initState();
    _loop();
  }

  @override
  void dispose() {
    _alive = false;
    super.dispose();
  }

  Future<void> _loop() async {
    while (_alive) {
      await Future<void>.delayed(const Duration(seconds: 3));
      if (!_alive || !mounted) return;
      if (_urls.length > 1) {
        setState(() => _showCard = !_showCard);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final urls = _urls;
    final url = urls.isEmpty
        ? null
        : urls.length == 1
            ? urls.first
            : (_showCard ? urls.last : urls.first);
    return CircleAvatar(
      radius: 52,
      backgroundColor: AppColors.primaryDark,
      backgroundImage: url == null ? null : NetworkImage(url),
      child: url == null
          ? PositionIcon(
              positionKey: widget.user.position,
              size: 72,
            )
          : null,
    );
  }
}

class PlayerSkillRatingsCard extends StatelessWidget {
  const PlayerSkillRatingsCard({super.key, required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    if (!user.hasSkillRatings) return const SizedBox.shrink();
    final l10n = context.l10n;
    final questions = RatingTestCatalog.forPosition(user.position);
    final overall = user.ratingOverall ??
        (user.ratingScores.isEmpty
            ? 0
            : (user.ratingScores.values.reduce((a, b) => a + b) /
                    user.ratingScores.length)
                .round());

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        decoration: AppDecorations.glassCard(radius: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFFFBBF24), Color(0xFFB45309)],
                    ),
                  ),
                  child: Center(
                    child: Text(
                      '$overall',
                      style: const TextStyle(
                        color: Color(0xFF1A1408),
                        fontWeight: FontWeight.w900,
                        fontSize: 26,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.ratingProfileTitle,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.adminRatingOverall,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ...questions.map((q) {
              final value = user.ratingScores[q.id] ?? 0;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    SizedBox(
                      width: 72,
                      child: Text(
                        l10n.ratingStatLabel(q.labelKey),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: (value.clamp(40, 99) - 40) / 59,
                          minHeight: 8,
                          backgroundColor:
                              AppColors.surfaceBorder.withValues(alpha: 0.5),
                          color: value >= 80
                              ? AppColors.rankGold
                              : AppColors.accentBright,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 28,
                      child: Text(
                        value == 0 ? '—' : '$value',
                        textAlign: TextAlign.end,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class RankProgressCard extends StatelessWidget {
  final int rankPoints;
  final String rank;

  const RankProgressCard({
    super.key,
    required this.rankPoints,
    required this.rank,
  });

  int _nextThreshold(int points) {
    if (points < 100) return 100;
    if (points < 300) return 300;
    if (points < 600) return 600;
    if (points < 1000) return 1000;
    return 1000;
  }

  int _currentThreshold(int points) {
    if (points < 100) return 0;
    if (points < 300) return 100;
    if (points < 600) return 300;
    if (points < 1000) return 600;
    return 1000;
  }

  String _nextRankName(int points, AppLocalizations l10n) {
    if (points < 100) return l10n.rankAmateur;
    if (points < 300) return l10n.rankIntermediate;
    if (points < 600) return l10n.rankProfessional;
    if (points < 1000) return l10n.rankStar;
    return l10n.rankStar;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final next = _nextThreshold(rankPoints);
    final current = _currentThreshold(rankPoints);
    final range = next - current;
    final progress = range > 0
        ? (rankPoints - current) / range
        : 1.0;
    final isMax = rankPoints >= 1000;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(18),
      decoration: AppDecorations.glassCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.rankGold.withValues(alpha: 0.3),
                      AppColors.rankGold.withValues(alpha: 0.1),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  color: AppColors.rankGold,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.rankYour(rank),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      isMax
                          ? l10n.rankMaxReached
                          : l10n.rankNext(_nextRankName(rankPoints, l10n)),
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                l10n.rankPointsCount(rankPoints),
                style: const TextStyle(
                  color: AppColors.accentBright,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: AppColors.cardElevated,
              color: AppColors.rankGold,
            ),
          ),
          if (!isMax) ...[
            const SizedBox(height: 6),
            Text(
              l10n.rankPointsToNext(next - rankPoints),
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 11,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class ProfileStatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const ProfileStatCard({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: AppDecorations.glassCard(radius: 16),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// Dual orbit counters: inner = in-circle (followers), outer = their circles (following).
class TrainingCircleStats extends StatelessWidget {
  final int followersCount;
  final int followingCount;
  final VoidCallback? onFollowersTap;
  final VoidCallback? onFollowingTap;

  const TrainingCircleStats({
    super.key,
    required this.followersCount,
    required this.followingCount,
    this.onFollowersTap,
    this.onFollowingTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: _OrbitStat(
              count: followersCount,
              label: l10n.followers,
              accent: AppColors.accentBright,
              ringSize: 56,
              onTap: onFollowersTap,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _OrbitStat(
              count: followingCount,
              label: l10n.following,
              accent: AppColors.primaryLight,
              ringSize: 68,
              onTap: onFollowingTap,
            ),
          ),
        ],
      ),
    );
  }
}

class _OrbitStat extends StatelessWidget {
  final int count;
  final String label;
  final Color accent;
  final double ringSize;
  final VoidCallback? onTap;

  const _OrbitStat({
    required this.count,
    required this.label,
    required this.accent,
    required this.ringSize,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
          decoration: AppDecorations.glassCard(radius: 18),
          child: Column(
            children: [
              SizedBox(
                width: ringSize,
                height: ringSize,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      size: Size(ringSize, ringSize),
                      painter: _OrbitRingPainter(
                        color: accent.withValues(alpha: 0.35),
                        strokeWidth: 3,
                      ),
                    ),
                    CustomPaint(
                      size: Size(ringSize * 0.72, ringSize * 0.72),
                      painter: _OrbitRingPainter(
                        color: accent,
                        strokeWidth: 2.5,
                        dash: true,
                      ),
                    ),
                    Text(
                      '$count',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: accent,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                label,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrbitRingPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final bool dash;

  _OrbitRingPainter({
    required this.color,
    required this.strokeWidth,
    this.dash = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    final rect = Offset.zero & size;
    if (!dash) {
      canvas.drawOval(rect.deflate(strokeWidth / 2), paint);
      return;
    }
    const segments = 12;
    for (var i = 0; i < segments; i++) {
      if (i.isOdd) continue;
      final start = (i / segments) * 6.28318530718;
      canvas.drawArc(
        rect.deflate(strokeWidth / 2),
        start,
        (1 / segments) * 6.28318530718,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _OrbitRingPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.dash != dash;
}

class JoinCircleButton extends StatelessWidget {
  final bool isJoined;
  final bool isMutual;
  final bool loading;
  final VoidCallback? onPressed;

  const JoinCircleButton({
    super.key,
    required this.isJoined,
    this.isMutual = false,
    this.loading = false,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final joined = isJoined;
    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          width: double.infinity,
          height: 50,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: joined
                ? null
                : LinearGradient(
                    colors: [
                      AppColors.primary,
                      AppColors.primaryLight,
                      AppColors.accentBright.withValues(alpha: 0.85),
                    ],
                  ),
            color: joined ? AppColors.cardElevated : null,
            border: joined
                ? Border.all(color: AppColors.accentBright.withValues(alpha: 0.5))
                : null,
            boxShadow: joined
                ? null
                : [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.35),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: loading ? null : onPressed,
              borderRadius: BorderRadius.circular(14),
              child: Center(
                child: loading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: Colors.white,
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 220),
                            transitionBuilder: (child, anim) => ScaleTransition(
                              scale: anim,
                              child: child,
                            ),
                            child: Icon(
                              joined
                                  ? Icons.person_remove_alt_1_rounded
                                  : Icons.person_add_alt_1_rounded,
                              key: ValueKey(joined),
                              color: joined
                                  ? AppColors.accentBright
                                  : Colors.white,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            joined ? l10n.unfollow : l10n.follow,
                            style: TextStyle(
                              color: joined
                                  ? AppColors.accentBright
                                  : Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
        if (isMutual) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.rankGold.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.rankGold.withValues(alpha: 0.45),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.handshake_rounded,
                  size: 16,
                  color: AppColors.rankGold,
                ),
                const SizedBox(width: 6),
                Text(
                  l10n.mutualTraining,
                  style: const TextStyle(
                    color: AppColors.rankGold,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class CirclePlayerCard extends StatelessWidget {
  final UserModel user;
  final Widget? trailing;
  final VoidCallback? onTap;

  const CirclePlayerCard({
    super.key,
    required this.user,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final initial = user.displayName.trim().isNotEmpty
        ? user.displayName.trim().substring(0, 1).toUpperCase()
        : '?';
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          padding: const EdgeInsets.all(12),
          decoration: AppDecorations.glassCard(radius: 16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: AppColors.primary.withValues(alpha: 0.25),
                backgroundImage: user.photoUrl != null && user.photoUrl!.isNotEmpty
                    ? NetworkImage(user.photoUrl!)
                    : null,
                child: user.photoUrl == null || user.photoUrl!.isEmpty
                    ? Text(
                        initial,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          fontSize: 18,
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.displayName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        if (user.position.isNotEmpty) ...[
                          PositionIcon(positionKey: user.position, size: 14, plain: true),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              l10n.positionLabel(user.position),
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Icon(
                          Icons.military_tech_rounded,
                          size: 14,
                          color: AppColors.rankGold,
                        ),
                        const SizedBox(width: 2),
                        Flexible(
                          child: Text(
                            l10n.displayRank(user.rank, points: user.rankPoints),
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 8),
                trailing!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class ProfileGuestView extends StatelessWidget {
  final VoidCallback onLogin;
  final VoidCallback onRegister;

  const ProfileGuestView({
    super.key,
    required this.onLogin,
    required this.onRegister,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              gradient: AppDecorations.heroGradient,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.4),
                  blurRadius: 30,
                ),
              ],
            ),
            child: const Icon(
              Icons.person_outline_rounded,
              size: 64,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 28),
          Text(
            l10n.buildAthleteProfile,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
          ),
          const SizedBox(height: 40),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: onLogin,
              icon: const Icon(Icons.login_rounded),
              label: Text(
                l10n.loginTitle,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton.icon(
              onPressed: onRegister,
              icon: const Icon(Icons.person_add_rounded),
              label: Text(
                l10n.registerTitle,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
