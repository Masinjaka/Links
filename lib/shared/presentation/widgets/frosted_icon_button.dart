import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/shared/presentation/widgets/frosted_pill.dart';

/// Round translucent button for one quick action (favourite, pin, share…):
/// a [FrostedPill] as wide as it is tall. [active] fills the icon with
/// [activeColor] (the accent by default), like a set favourite.
class FrostedIconButton extends StatelessWidget {
  const FrostedIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.activeIcon,
    this.active = false,
    this.activeColor,
    this.size = 40,
  });

  final IconData icon;
  final IconData? activeIcon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool active;
  final Color? activeColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = active
        ? activeColor ?? LinkVaultThemeTokens.primary(context)
        : LinkVaultThemeTokens.ink(context);
    return Semantics(
      button: true,
      selected: active,
      child: FrostedPill(
        height: size,
        width: size,
        strength: 1.25,
        tooltip: tooltip,
        onTap: onPressed,
        child: Center(
          child: Icon(
            active ? activeIcon ?? icon : icon,
            size: size * .5,
            color: color,
          ),
        ),
      ),
    );
  }
}
