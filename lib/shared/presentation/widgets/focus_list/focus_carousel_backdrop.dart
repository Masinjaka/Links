import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_carousel_edge_fade.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_carousel_shade.dart';

/// Atmosphere behind and around the focus carousel: a soft shade of the
/// focused card's colour at the top and bottom, and the list itself fading
/// out towards both edges. The list sits on the plain page background.
class FocusCarouselBackdrop extends StatelessWidget {
  const FocusCarouselBackdrop({
    super.key,
    required this.color,
    required this.obscuredBottom,
    required this.child,
    this.bleed = 24,
  });

  /// Focused card colour; null shows no shade.
  final Color? color;

  /// Height covered by floating chrome at the bottom.
  final double obscuredBottom;

  /// How far the shade reaches past the sides (into the page padding).
  final double bleed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final background = LinkVaultThemeTokens.background(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final height = constraints.maxHeight;
        return TweenAnimationBuilder<Color?>(
          tween: ColorTween(end: color ?? Colors.transparent),
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOut,
          child: child,
          builder: (context, shade, list) {
            final tint = FocusCarouselShade(shade ?? Colors.transparent);
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: -bleed,
                  right: -bleed,
                  top: 0,
                  bottom: 0,
                  child: IgnorePointer(child: tint),
                ),
                list!,
                Positioned.fill(
                  child: IgnorePointer(
                    child: FocusCarouselEdgeFade(
                      shade: tint,
                      background: background,
                      height: height,
                      obscuredBottom: obscuredBottom,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
