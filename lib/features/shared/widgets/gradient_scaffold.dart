import 'package:flutter/material.dart';
import '../../../core/theme/app_decorations.dart';

/// خلفية متدرجة موحّدة لكل الشاشات
class GradientScaffold extends StatelessWidget {
  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final FloatingActionButtonLocation? floatingActionButtonLocation;

  /// داخل [BottomNavShell] — يمنع تعارض Scaffold المتداخلة مع الشريط السفلي.
  final bool nested;

  const GradientScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.floatingActionButtonLocation,
    this.nested = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: nested
          ? null
          : const BoxDecoration(gradient: AppDecorations.screenGradient),
      child: Scaffold(
        primary: !nested,
        backgroundColor: Colors.transparent,
        appBar: appBar,
        body: body,
        bottomNavigationBar: bottomNavigationBar,
        floatingActionButton: floatingActionButton,
        floatingActionButtonLocation: floatingActionButtonLocation,
      ),
    );
  }
}
