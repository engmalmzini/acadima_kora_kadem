import 'package:flutter/material.dart';

import '../../core/constants/admin_config.dart';
import 'admin_remote_controls_screen.dart';

/// يفتح لوحة التحكم المخفية إذا تطابق النص مع الكود السري.
bool tryOpenHiddenAdminPanel(
  String query, {
  required NavigatorState? navigator,
}) {
  if (!isAdminAccessCode(query)) return false;
  if (navigator == null) return false;

  navigator.push<void>(
    MaterialPageRoute(builder: (_) => const AdminRemoteControlsScreen()),
  );
  return true;
}
