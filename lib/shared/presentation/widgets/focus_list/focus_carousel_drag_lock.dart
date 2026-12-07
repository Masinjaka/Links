import 'package:flutter/widgets.dart';

/// Scroll behaviour that keeps a focus carousel from dragging or flinging
/// by itself (its stepper drives it), without glow or scrollbar.
class FocusCarouselDragLock extends ScrollBehavior {
  const FocusCarouselDragLock();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const NeverScrollableScrollPhysics();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}
