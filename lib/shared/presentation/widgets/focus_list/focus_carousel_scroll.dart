import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'package:linkvault/shared/presentation/widgets/focus_list/focus_carousel_layout.dart';

/// Scroll state of a focus carousel: its controller, the slot weights it is
/// laid out with, and a tick for widgets that follow the scroll position.
class FocusCarouselScroll {
  FocusCarouselScroll() {
    controller.addListener(_onScrolled);
  }

  final controller = CarouselController();

  /// Bumped whenever the carousel moves.
  final ticks = ValueNotifier(0);

  List<int> _weights = const [1];
  bool _hasLayout = false;
  bool _tickPending = false;
  bool _disposed = false;

  /// Keeps the same list while the slots don't change: the carousel compares
  /// weights by identity and repositions itself on every new list. A
  /// collapsed (zero-height) carousel has no slots, so it keeps its last
  /// ones, and it can only take new ones once it has a size again: until
  /// then [rebuild] is asked for after each frame.
  List<int> weightsOf(FocusCarouselLayout layout, VoidCallback rebuild) {
    final weights = layout.weights;
    if (weights.isEmpty || listEquals(weights, _weights)) return _weights;
    final scheduler = SchedulerBinding.instance;
    if (_collapsed) {
      scheduler.addPostFrameCallback((_) => _disposed ? null : rebuild());
      return _weights;
    }
    // New slot sizes can leave the carousel between two items; settle it
    // back onto the nearest one once it has been laid out with them.
    if (_hasLayout) scheduler.addPostFrameCallback(_snap);
    _hasLayout = true;
    return _weights = weights;
  }

  bool get _collapsed {
    if (!controller.hasClients) return false;
    final position = controller.position;
    return position.hasViewportDimension && position.viewportDimension == 0;
  }

  /// Pixels the carousel scrolls to move by one item.
  double get unit {
    if (!controller.hasClients) return 0;
    final position = controller.position;
    if (!position.hasViewportDimension) return 0;
    final viewport = position.viewportDimension;
    final sum = _weights.fold(0, (total, weight) => total + weight);
    return viewport * _weights.first / sum;
  }

  /// Index of the item in the focused slot, fractional while scrolling.
  double get position {
    final step = unit;
    return step > 0 ? controller.offset / step : 0;
  }

  /// Glides [index] into the focused slot over [duration] (at once when
  /// [instant]).
  void focus(
    int index, {
    required bool instant,
    Duration duration = const Duration(milliseconds: 320),
  }) {
    controller.animateToItem(
      index,
      duration: instant ? Duration.zero : duration,
      curve: Curves.easeOutCubic,
    );
  }

  void _snap(Duration _) {
    final step = unit;
    if (_disposed || step <= 0) return;
    final position = controller.position;
    if (position.isScrollingNotifier.value) return;
    final target = (position.pixels / step).round() * step;
    if ((target - position.pixels).abs() > .5) {
      controller.jumpTo(
        target.clamp(position.minScrollExtent, position.maxScrollExtent),
      );
    }
  }

  /// The carousel also moves while it is being rebuilt (when its slots
  /// change size); listeners above it can't rebuild then, so that tick
  /// waits for the end of the frame.
  void _onScrolled() {
    final scheduler = SchedulerBinding.instance;
    if (scheduler.schedulerPhase != SchedulerPhase.persistentCallbacks) {
      ticks.value++;
      return;
    }
    if (_tickPending) return;
    _tickPending = true;
    scheduler.addPostFrameCallback((_) {
      _tickPending = false;
      if (!_disposed) ticks.value++;
    });
  }

  void dispose() {
    _disposed = true;
    controller.removeListener(_onScrolled);
    controller.dispose();
    ticks.dispose();
  }
}
