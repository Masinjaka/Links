import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/features/settings/presentation/widgets/settings_theme_preview.dart';
import 'package:linkvault/features/settings/provider/settings_providers.dart';

/// One theme to pick: a small drawing of the app in it and its name. The
/// chosen one is ringed with the accent.
class SettingsThemeTile extends StatelessWidget {
  const SettingsThemeTile({
    super.key,
    required this.theme,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final AppThemePreference theme;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  static const _radius = 16.0;

  @override
  Widget build(BuildContext context) {
    final accent = LinkVaultThemeTokens.primary(context);
    final ink = LinkVaultThemeTokens.ink(context);
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              height: 62,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(_radius + 3),
                border: Border.all(
                  width: 2,
                  color: selected ? accent : ink.withValues(alpha: .12),
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(_radius - 2),
                child: SettingsThemePreview(theme: theme, accent: accent),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                color: selected
                    ? ink
                    : LinkVaultThemeTokens.secondaryInk(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
