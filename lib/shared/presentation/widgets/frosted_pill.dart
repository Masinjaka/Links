import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';

/// Translucent pill the sheet's colour shows through, like the list's
/// cards: the add sheets' choices and small actions. With [width] equal to
/// [height] it is a round button. [color] fills it solid instead (an
/// accent call to action among frosted ones).
class FrostedPill extends StatelessWidget {
  const FrostedPill({
    super.key,
    required this.child,
    this.onTap,
    this.height = 48,
    this.width,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
    this.strength = 1,
    this.tooltip,
    this.color,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double height;
  final double? width;
  final EdgeInsetsGeometry padding;

  /// Opacity of the frost relative to the cards' glass (1 = same).
  final double strength;
  final String? tooltip;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final glass =
        color ??
        LinkVaultThemeTokens.ink(
          context,
        ).withValues(alpha: (.08 * strength).clamp(0.0, 1.0));
    final pill = Material(
      color: glass,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: height,
          width: width,
          child: Padding(
            padding: width == null ? padding : EdgeInsets.zero,
            child: child,
          ),
        ),
      ),
    );
    final label = tooltip;
    return label == null ? pill : Tooltip(message: label, child: pill);
  }
}
