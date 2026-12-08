import 'package:flutter/material.dart';

import 'package:linkvault/shared/presentation/widgets/focus_list/focus_carousel_shade.dart';

/// Fades the focus carousel out towards its top and bottom edges by
/// painting over them what lies behind the list (the page [background]
/// under the [shade]). It looks like a mask on the list, without drawing
/// the whole list offscreen on every scroll frame.
class FocusCarouselEdgeFade extends StatelessWidget {
  const FocusCarouselEdgeFade({
    super.key,
    required this.shade,
    required this.background,
    required this.height,
    required this.obscuredBottom,
  });

  final FocusCarouselShade shade;
  final Color background;
  final double height;

  /// Height covered by floating chrome at the bottom: the list is gone a
  /// little way into it.
  final double obscuredBottom;

  /// Height of the fade at the top, and before the bottom edge.
  static const fade = 36.0;

  /// What lies behind the list at [position] (0 = top, 1 = bottom).
  Color _behind(double position) =>
      Color.alphaBlend(shade.at(position), background);

  @override
  Widget build(BuildContext context) {
    if (height <= 0) return const SizedBox.shrink();
    final top = (fade / height).clamp(0.0, .5);
    final end = ((height - obscuredBottom * .6) / height).clamp(.5, 1.0);
    final start = (end - fade / height).clamp(.5, 1.0);
    return DecoratedBox(
      key: const Key('focus-carousel-edge-fade'),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            _behind(0),
            _behind(top).withValues(alpha: 0),
            _behind(start).withValues(alpha: 0),
            _behind(end),
            _behind(1),
          ],
          stops: [0, top, start, end, 1],
        ),
      ),
    );
  }
}
