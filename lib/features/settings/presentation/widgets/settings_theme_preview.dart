import 'package:flutter/material.dart';

import 'package:linkvault/features/settings/provider/settings_providers.dart';

/// A tiny drawing of the app in a theme: a page with an accent dot and two
/// lines of text. System shows the light half beside the dark one.
class SettingsThemePreview extends StatelessWidget {
  const SettingsThemePreview({
    super.key,
    required this.theme,
    required this.accent,
  });

  final AppThemePreference theme;
  final Color accent;

  static const _light = (Color(0xFFFFFFFF), Color(0xFF000000));
  static const _dark = (Color(0xFF121212), Color(0xFFFFFFFF));

  @override
  Widget build(BuildContext context) {
    return switch (theme) {
      AppThemePreference.light => _page(_light, true),
      AppThemePreference.dark => _page(_dark, true),
      AppThemePreference.system => Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: _page(_light, true)),
          Expanded(child: _page(_dark, false)),
        ],
      ),
    };
  }

  Widget _page((Color, Color) colors, bool showDot) {
    final (paper, ink) = colors;
    return ColoredBox(
      color: paper,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 12, 10, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox.square(
              dimension: 10,
              child: showDot
                  ? DecoratedBox(
                      decoration: BoxDecoration(
                        color: accent,
                        shape: BoxShape.circle,
                      ),
                    )
                  : null,
            ),
            const SizedBox(height: 7),
            _line(ink.withValues(alpha: .8), .9),
            const SizedBox(height: 5),
            _line(ink.withValues(alpha: .3), .6),
          ],
        ),
      ),
    );
  }

  Widget _line(Color color, double widthFactor) {
    return FractionallySizedBox(
      widthFactor: widthFactor,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
        ),
        child: const SizedBox(height: 5),
      ),
    );
  }
}
