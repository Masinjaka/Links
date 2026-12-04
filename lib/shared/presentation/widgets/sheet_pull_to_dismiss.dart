import 'package:flutter/material.dart';

import 'package:linkvault/shared/presentation/widgets/sheet_grab_handle.dart';

/// Lets a bottom sheet close without a close button. The sheet itself drags
/// down from any area that doesn't scroll (and from the grab handle strip);
/// a scrolling list closes it when pulled down past its top.
class SheetPullToDismiss extends StatefulWidget {
  const SheetPullToDismiss({
    super.key,
    required this.child,
    this.showHandle = true,
    this.handleColor,
  });

  final Widget child;

  /// Draws the grab handle over the top of [child]. Sheets that already
  /// lay out their own handle turn this off.
  final bool showHandle;

  /// Colour of the grab handle (the surface colour when null).
  final Color? handleColor;

  @override
  State<SheetPullToDismiss> createState() => _SheetPullToDismissState();
}

class _SheetPullToDismissState extends State<SheetPullToDismiss> {
  /// How far past the top the list has to be pulled to close the sheet.
  static const _threshold = 72.0;

  var _pulled = 0.0;
  var _closing = false;

  bool _onScroll(ScrollNotification notification) {
    if (_closing ||
        notification.depth != 0 ||
        notification.metrics.axis != Axis.vertical) {
      return false;
    }
    if (notification is ScrollStartNotification) _pulled = 0;
    var pull = 0.0;
    if (notification is OverscrollNotification &&
        notification.dragDetails != null &&
        notification.overscroll < 0) {
      // Clamping physics (Android): the list stops at the top and reports
      // the rest of the drag as overscroll.
      pull = _pulled -= notification.overscroll;
    } else if (notification is ScrollUpdateNotification &&
        notification.dragDetails != null) {
      // Bouncing physics (iOS): the list itself moves past its top.
      final metrics = notification.metrics;
      pull = metrics.minScrollExtent - metrics.pixels;
    }
    if (pull >= _threshold) {
      _closing = true;
      Navigator.of(context).maybePop();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final content = NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: widget.child,
    );
    if (!widget.showHandle) return content;
    return Stack(
      children: [
        content,
        // An opaque strip keeps drags here away from the list below, so
        // they move the sheet itself.
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 24,
          child: Listener(
            behavior: HitTestBehavior.opaque,
            child: Align(
              alignment: const Alignment(0, -.1),
              child: SheetGrabHandle(color: widget.handleColor),
            ),
          ),
        ),
      ],
    );
  }
}
