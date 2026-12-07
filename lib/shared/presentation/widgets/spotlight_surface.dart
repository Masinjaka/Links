import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';

/// Background of the add and details sheets (and their full-page versions):
/// the plain page colour, clipped to [borderRadius].
class SpotlightSurface extends StatelessWidget {
  const SpotlightSurface({
    super.key,
    required this.child,
    this.borderRadius = BorderRadius.zero,
  });

  final BorderRadius borderRadius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: LinkVaultThemeTokens.background(context),
      shape: RoundedRectangleBorder(borderRadius: borderRadius),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}
