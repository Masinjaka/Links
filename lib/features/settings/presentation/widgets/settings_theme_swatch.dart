import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/features/settings/provider/settings_providers.dart';

/// A small picture of a theme for the theme sheet: white, near-black, or
/// half of each for System.
class SettingsThemeSwatch extends StatelessWidget {
  const SettingsThemeSwatch({super.key, required this.theme});

  final AppThemePreference theme;

  static const _light = Colors.white;
  static const _dark = Color(0xFF141414);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 30,
      clipBehavior: Clip.antiAlias,
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: LinkVaultThemeTokens.ink(context).withValues(alpha: .18),
        ),
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: theme == AppThemePreference.dark ? _dark : _light,
      ),
      child: theme == AppThemePreference.system
          ? const Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: ColoredBox(color: _light)),
                Expanded(child: ColoredBox(color: _dark)),
              ],
            )
          : null,
    );
  }
}
