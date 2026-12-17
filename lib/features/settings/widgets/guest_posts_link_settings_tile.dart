import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/guest_post_provider.dart';
import '../../auth/guest_posts_claim_flow.dart';
import '../../settings/widgets/settings_tile.dart';

class GuestPostsLinkSettingsTile extends ConsumerStatefulWidget {
  const GuestPostsLinkSettingsTile({super.key});

  @override
  ConsumerState<GuestPostsLinkSettingsTile> createState() =>
      _GuestPostsLinkSettingsTileState();
}

class _GuestPostsLinkSettingsTileState
    extends ConsumerState<GuestPostsLinkSettingsTile> {
  bool? _linked;
  int _unclaimedCount = 0;
  bool _loading = true;
  bool _updating = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final user = ref.read(currentUserProvider).value;
    final localPref =
        await ref.read(guestPostServiceProvider).getLinkGuestPostsPreference();
    final localIds =
        await ref.read(guestPostServiceProvider).getLocalGuestPostIds();
    final count = localIds.isEmpty ? 0 : await countUnclaimedGuestPosts(ref);

    if (mounted) {
      setState(() {
        _linked = user?.linkGuestPosts ?? localPref ?? false;
        _unclaimedCount = count;
        _loading = false;
      });
    }
  }

  Future<void> _onChanged(bool value) async {
    if (_updating) return;
    setState(() => _updating = true);

    try {
      await setGuestPostsLinkPreference(ref: ref, link: value);
      if (mounted) {
        final l10n = context.l10n;
        setState(() {
          _linked = value;
          _unclaimedCount = value ? 0 : _unclaimedCount;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor:
                value ? AppColors.success : AppColors.cardBackground,
            content: Text(
              value
                  ? l10n.linkGuestPostsEnabled
                  : l10n.linkGuestPostsDisabled,
            ),
          ),
        );
        if (!value) {
          final count = await countUnclaimedGuestPosts(ref);
          if (mounted) setState(() => _unclaimedCount = count);
        }
      }
    } finally {
      if (mounted) setState(() => _updating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    if (_loading) {
      return SettingsTile(
        icon: Icons.link_rounded,
        title: l10n.linkGuestPostsSettingTitle,
        subtitle: l10n.settingsLoading,
        iconColor: AppColors.primaryLight,
      );
    }

    if (_unclaimedCount == 0 && _linked != true) {
      return const SizedBox.shrink();
    }

    final hasUnclaimed = _unclaimedCount > 0;
    final subtitle = hasUnclaimed
        ? '${l10n.linkGuestPostsSettingSubtitle} (${l10n.unlinkedCount(_unclaimedCount)})'
        : (_linked == true
            ? l10n.guestPostsLinkedToName
            : l10n.linkGuestPostsSettingSubtitle);

    return SettingsTile(
      icon: Icons.link_rounded,
      title: l10n.linkGuestPostsSettingTitle,
      subtitle: subtitle,
      iconColor: AppColors.primaryLight,
      trailing: _updating
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Switch.adaptive(
              value: _linked ?? false,
              activeColor: AppColors.accentBright,
              onChanged: hasUnclaimed || _linked != true ? _onChanged : null,
            ),
      onTap: hasUnclaimed || _linked != true
          ? () => _onChanged(!(_linked ?? false))
          : null,
    );
  }
}
