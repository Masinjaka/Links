import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

/// Soft shade of the focused card's colour behind the focus carousel: it
/// rises softly from the top edge (no hard line under the page header),
/// clears around the focused card and deepens at the bottom.
class FocusCarouselShade extends StatelessWidget {
  const FocusCarouselShade(this.color, {super.key});

  final Color color;

  static const _stops = [0.0, .1, .3, .62, 1.0];
  static const _strengths = [0.0, .14, 0.0, 0.0, .24];

  /// The shade's colour at [position] (0 = top, 1 = bottom).
  Color at(double position) {
    final p = position.clamp(0.0, 1.0);
    var i = 1;
    while (i < _stops.length - 1 && _stops[i] < p) {
      i++;
    }
    final span = _stops[i] - _stops[i - 1];
    final f = span == 0 ? 0.0 : (p - _stops[i - 1]) / span;
    final strength = lerpDouble(_strengths[i - 1], _strengths[i], f)!;
    return color.withValues(alpha: color.a * strength);
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [for (final stop in _stops) at(stop)],
          stops: _stops,
        ),
      ),
    );
  }
}
