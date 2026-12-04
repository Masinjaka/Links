import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';

enum FocusCardSlot { media, footer }

/// Lays out a focus card: the footer is centred while collapsed and slides
/// to the bottom as the card expands; the media fills the space above it.
class FocusCardLayoutDelegate extends MultiChildLayoutDelegate {
  FocusCardLayoutDelegate({required this.focus});

  final double focus;

  @override
  void performLayout(Size size) {
    final footer = layoutChild(
      FocusCardSlot.footer,
      BoxConstraints(
        minWidth: size.width,
        maxWidth: size.width,
        maxHeight: size.height,
      ),
    );
    final free = math.max(0.0, size.height - footer.height);
    final top = lerpDouble(free / 2, free, focus)!;
    positionChild(FocusCardSlot.footer, Offset(0, top));
    layoutChild(
      FocusCardSlot.media,
      BoxConstraints.tight(Size(size.width, top)),
    );
    positionChild(FocusCardSlot.media, Offset.zero);
  }

  @override
  bool shouldRelayout(FocusCardLayoutDelegate oldDelegate) =>
      oldDelegate.focus != focus;
}
