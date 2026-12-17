import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../l10n/app_localizations.dart';

class SettingsSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback onClear;
  final bool lightStyle;

  const SettingsSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    this.onSubmitted,
    required this.onClear,
    this.lightStyle = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final borderRadius = BorderRadius.circular(16);
    final decoration = lightStyle
        ? BoxDecoration(
            color: const Color(0xFFF3F3F3),
            borderRadius: borderRadius,
            border: Border.all(color: const Color(0xFFE0E0E0)),
          )
        : AppDecorations.glassCard(radius: 16);

    return Container(
      decoration: decoration,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        textInputAction: TextInputAction.search,
        style: TextStyle(
          fontSize: 15,
          color: lightStyle ? const Color(0xFF111111) : null,
        ),
        decoration: InputDecoration(
          hintText: l10n.settingsSearchHint,
          hintStyle: TextStyle(
            color: lightStyle ? const Color(0xFF999999) : AppColors.textMuted,
          ),
          prefixIcon: Icon(
            Icons.search_rounded,
            color: lightStyle ? const Color(0xFF999999) : AppColors.textMuted,
          ),
          suffixIcon: controller.text.isNotEmpty
              ? IconButton(
                  icon: Icon(
                    Icons.close_rounded,
                    color: lightStyle
                        ? const Color(0xFF999999)
                        : AppColors.textMuted,
                    size: 20,
                  ),
                  onPressed: onClear,
                )
              : null,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }
}
