import '../../l10n/app_localizations.dart';
import '../../core/theme/app_decorations.dart';
import '../community/community_screen.dart';
import '../profile/profile_screen.dart';
import '../settings/settings_screen.dart';
import '../training/training_home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'widgets/animated_tab_switcher.dart';
import 'widgets/admob_top_banner.dart';
import 'widgets/modern_bottom_nav_bar.dart';

class BottomNavShell extends ConsumerStatefulWidget {
  const BottomNavShell({super.key});

  @override
  ConsumerState<BottomNavShell> createState() => _BottomNavShellState();
}

class _BottomNavShellState extends ConsumerState<BottomNavShell> {
  late int _currentIndex;

  List<NavTabItem> _tabs(AppLocalizations l10n) => [
        NavTabItem(
          icon: Icons.fitness_center_rounded,
          label: l10n.navTraining,
          route: '/home',
        ),
        NavTabItem(
          icon: Icons.people_rounded,
          label: l10n.navCommunity,
          route: '/community',
        ),
        NavTabItem(
          icon: Icons.person_rounded,
          label: l10n.navProfile,
          route: '/profile',
        ),
        NavTabItem(
          icon: Icons.settings_rounded,
          label: l10n.navSettings,
          route: '/settings',
        ),
      ];

  List<Widget> get _screens => const [
        TrainingHomeScreen(),
        CommunityScreen(),
        ProfileScreen(),
        SettingsScreen(),
      ];

  int _indexFromPath(String path) {
    if (path.startsWith('/community')) return 1;
    if (path.startsWith('/profile')) return 2;
    if (path.startsWith('/settings')) return 3;
    return 0;
  }

  @override
  void initState() {
    super.initState();
    _currentIndex = 0;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final path = GoRouterState.of(context).uri.path;
    final index = _indexFromPath(path);
    if (index != _currentIndex) {
      setState(() => _currentIndex = index);
    }
  }

  void _onTabTap(int index, List<NavTabItem> tabs) {
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);
    context.go(tabs[index].route);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tabs = _tabs(l10n);
    const navBarHeight = 60.0;
    const navOuterPadding = 12.0;
    final bottomInset =
        MediaQuery.paddingOf(context).bottom + navOuterPadding + navBarHeight;

    return Container(
      decoration: const BoxDecoration(gradient: AppDecorations.screenGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: true,
        body: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.only(bottom: bottomInset),
            child: Column(
              children: [
                const AdMobTopBanner(),
                Expanded(
                  child: AnimatedTabSwitcher(
                    currentIndex: _currentIndex,
                    child: _screens[_currentIndex],
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: ModernBottomNavBar(
          currentIndex: _currentIndex,
          tabs: tabs,
          onTap: (index) => _onTabTap(index, tabs),
        ),
      ),
    );
  }
}
