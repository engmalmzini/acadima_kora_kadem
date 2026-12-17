import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/theme/app_decorations.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/app_config_provider.dart';

/// لوحة تحكم مختصرة — تُفتح من الشاشة البيضاء عبر الكود السري.
class AdminRemoteControlsScreen extends ConsumerStatefulWidget {
  const AdminRemoteControlsScreen({super.key});

  @override
  ConsumerState<AdminRemoteControlsScreen> createState() =>
      _AdminRemoteControlsScreenState();
}

class _AdminRemoteControlsScreenState
    extends ConsumerState<AdminRemoteControlsScreen> {
  bool _savingAds = false;
  bool _savingKill = false;

  Future<void> _toggleAds(bool value) async {
    setState(() => _savingAds = true);
    try {
      await ref.read(appConfigProvider.notifier).setAdsEnabled(value);
      if (!mounted) return;
      _showResult(true);
    } catch (_) {
      if (!mounted) return;
      _showResult(false);
    } finally {
      if (mounted) setState(() => _savingAds = false);
    }
  }

  Future<void> _toggleKillSwitch(bool value) async {
    setState(() => _savingKill = true);
    try {
      await ref.read(appConfigProvider.notifier).setAppDisabled(value);
      if (!mounted) return;
      _showResult(true);
      if (value) {
        Navigator.of(context, rootNavigator: true)
            .popUntil((route) => route.isFirst);
      }
    } catch (_) {
      if (!mounted) return;
      _showResult(false);
    } finally {
      if (mounted) setState(() => _savingKill = false);
    }
  }

  void _showResult(bool ok) {
    final l10n = context.l10n;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? l10n.adminConfigSaved : l10n.adminConfigFailed),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final config = ref.watch(appConfigProvider);

    return Container(
      decoration: const BoxDecoration(gradient: AppDecorations.screenGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(l10n.adminRemoteControlsTitle),
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            _AdminSwitchCard(
              icon: Icons.ads_click_rounded,
              iconColor: AppColors.accentBright,
              title: l10n.adminAdsEnabledLabel,
              subtitle: config.adsEnabled
                  ? l10n.adminAdsOnHint
                  : l10n.adminAdsOffHint,
              value: config.adsEnabled,
              busy: _savingAds,
              onChanged: _toggleAds,
            ),
            const SizedBox(height: 14),
            _AdminSwitchCard(
              icon: Icons.block_rounded,
              iconColor: AppColors.errorRed,
              title: l10n.adminAppDisabledLabel,
              subtitle: config.appDisabled
                  ? l10n.adminAppDisabledOnHint
                  : l10n.adminAppDisabledOffHint,
              value: config.appDisabled,
              busy: _savingKill,
              onChanged: _toggleKillSwitch,
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminSwitchCard extends StatelessWidget {
  const _AdminSwitchCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.busy,
    required this.onChanged,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool value;
  final bool busy;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: AppDecorations.glassCard(radius: 18),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          if (busy)
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            Switch.adaptive(
              value: value,
              activeColor: AppColors.accentBright,
              onChanged: onChanged,
            ),
        ],
      ),
    );
  }
}
