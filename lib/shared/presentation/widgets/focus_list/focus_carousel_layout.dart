import 'dart:math' as math;

/// Slot sizes for the vertical focus carousel: one large focused slot in
/// the middle of the visible area, then pills that get smaller the further
/// they are from it, down to a thin pill at each edge. Weights are pixel heights, so the carousel (which
/// normalises them by their sum) lays slots out exactly at these sizes.
class FocusCarouselLayout {
  const FocusCarouselLayout({
    required this.height,
    this.obscuredBottom = 0,
    this.pill = 60,
  });

  /// Height of the carousel.
  final double height;

  /// Part of the bottom covered by floating chrome (the navigation bar).
  /// The focused slot is centred in the space above it.
  final double obscuredBottom;

  /// Height of the pills right next to the focused slot.
  final double pill;

  /// Each further pill is this much of the previous one, down to [minPill].
  static const step = .86;
  static const minPill = 40.0;

  double get visible => math.max(height - obscuredBottom, 0);

  double get focus => (visible * .62).clamp(math.min(240, height), 480);

  List<int> get weights {
    final above = math.max((visible - focus) / 2, 0.0);
    final below = math.max(height - above - focus, 0.0);
    return [
      ..._fill(above).reversed,
      focus.round(),
      ..._fill(below),
    ].where((weight) => weight > 0).toList(growable: false);
  }

  /// Focus of an item laid out at [extent]: 1 in the focused slot, 0 at pill
  /// size and below.
  double focusOf(double extent) {
    if (focus <= pill) return 1;
    return ((extent - pill) / (focus - pill)).clamp(0.0, 1.0);
  }

  /// How far an item has shrunk below pill size (0 = pill, 1 = gone).
  double shrinkOf(double extent) => (1 - extent / pill).clamp(0.0, 1.0);

  /// Slots from the focus outward: shrinking pills while they fit, then
  /// one smaller edge pill; a sliver too thin to read joins the last pill.
  List<int> _fill(double space) {
    final slots = <double>[];
    var left = space;
    var size = pill;
    while (left >= size) {
      slots.add(size);
      left -= size;
      size = math.max(size * step, minPill);
    }
    if (left >= 16) {
      slots.add(left);
    } else if (slots.isNotEmpty) {
      slots[slots.length - 1] += left;
    } else if (left > 0) {
      slots.add(left);
    }
    return [for (final slot in slots) slot.round()];
  }
}
