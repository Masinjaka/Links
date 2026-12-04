import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';

/// Readable shades of a picture's colour, for text and rules drawn on a
/// sheet washed with it. Without a picture colour the accent stands in.
abstract final class WashTint {
  /// Small labels (kickers, section labels): a pale shade on dark
  /// surfaces, a deep one on light surfaces.
  static Color label(BuildContext context, Color? wash) =>
      _shade(context, wash, dark: .82, light: .32);

  /// Accent rules and markers: more colour, less contrast than [label].
  static Color rule(BuildContext context, Color? wash) =>
      _shade(context, wash, dark: .68, light: .45);

  static Color _shade(
    BuildContext context,
    Color? wash, {
    required double dark,
    required double light,
  }) {
    final base = wash ?? LinkVaultThemeTokens.primary(context);
    final hsl = HSLColor.fromColor(base);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Washed-out pictures stay a little tinted rather than turning grey.
    final saturation = hsl.saturation < .35 ? hsl.saturation : .85;
    return hsl
        .withSaturation(saturation)
        .withLightness(isDark ? dark : light)
        .toColor();
  }
}
