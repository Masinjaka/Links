import 'package:flutter/material.dart';

/// Where one item of the focus carousel currently is, and how it should
/// look there.
@immutable
class FocusItemState {
  const FocusItemState({
    required this.focus,
    required this.shrink,
    required this.onFocus,
    this.accent,
    this.reflection = 0,
    this.reflectionColor,
    this.reflectionFromBelow = false,
  });

  /// 1 in the centred slot, 0 at pill size.
  final double focus;

  /// Grows above 0 as the item gets smaller than the nearest pill: it is
  /// drawn narrower, fainter and with a smaller title.
  final double shrink;

  /// Scrolls the item into the centre.
  final VoidCallback onFocus;

  /// Dominant colour of the item's own picture (tints it when focused).
  final Color? accent;

  /// 0..1: how much of the focused neighbour's colour this item reflects
  /// (strongest for the two items right next to the focused one).
  final double reflection;
  final Color? reflectionColor;

  /// True when the focused item is below this one.
  final bool reflectionFromBelow;
}
