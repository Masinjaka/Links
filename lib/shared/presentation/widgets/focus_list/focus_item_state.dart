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
    this.near = false,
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

  /// 0..1: how much of the focused card's colour this item takes on
  /// (strongest for the item right under the focused one).
  final double reflection;
  final Color? reflectionColor;

  /// Next to the focused item: its picture loads ahead (unseen), so it is
  /// ready the moment the item starts to open.
  final bool near;

  /// Equal when the item looks the same ([onFocus] only depends on the
  /// item), so a card is redrawn only when it actually changes.
  @override
  bool operator ==(Object other) =>
      other is FocusItemState &&
      other.focus == focus &&
      other.shrink == shrink &&
      other.accent == accent &&
      other.reflection == reflection &&
      other.reflectionColor == reflectionColor &&
      other.near == near;

  @override
  int get hashCode =>
      Object.hash(focus, shrink, accent, reflection, reflectionColor, near);
}
