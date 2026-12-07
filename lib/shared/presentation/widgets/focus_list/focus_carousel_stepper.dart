import 'package:flutter/material.dart';

import 'package:linkvault/shared/presentation/widgets/focus_list/focus_carousel_drag_lock.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_carousel_scroll.dart';

/// Scrolls a focus carousel like a page view. A slow drag follows the
/// finger, and the card in view when it lets go stays. A quick swipe moves
/// just to the next card (up) or the previous one (down) and stays there:
/// under the swiping finger the cards only begin to change places, and
/// once it lets go the focused card folds into a pill while the next one
/// opens up, gliding to rest over [swipeGlide]. A fling never carries the
/// list further. Pulled down past the first
/// card, it reports overscroll, so a sheet around it can still be pulled
/// closed.
class FocusCarouselStepper extends StatefulWidget {
  const FocusCarouselStepper({
    super.key,
    required this.scroll,
    required this.itemCount,
    required this.child,
  });

  final FocusCarouselScroll scroll;
  final int itemCount;
  final Widget child;

  /// Release speed (logical pixels per second) that counts as a swipe.
  static const flingVelocity = 250.0;

  /// A gesture this young and fast is a swipe, not a drag.
  static const swipeWindow = Duration(milliseconds: 300);

  /// Average finger speed (logical pixels per second) of a swipe.
  static const swipeSpeed = 250.0;

  /// Finger travel (logical pixels) that makes a swipe change card even
  /// when it lets go without speed.
  static const swipeDistance = 24.0;

  /// Share of a card the list follows a swiping finger; the rest of the
  /// change is animated once the finger lets go.
  static const swipeLead = .25;

  /// The change of card after a swipe: quick, so the list keeps up with
  /// the next swipe.
  static const swipeGlide = Duration(milliseconds: 300);

  /// Settling onto the card in view after a drag.
  static const settleGlide = Duration(milliseconds: 250);

  @override
  State<FocusCarouselStepper> createState() => _FocusCarouselStepperState();
}

class _FocusCarouselStepperState extends State<FocusCarouselStepper> {
  final _watch = Stopwatch();
  Duration? _startStamp;
  Duration _elapsed = Duration.zero;
  double _travel = 0;
  int _from = 0;

  /// Set once the gesture has shown it is a drag; it never turns back
  /// into a swipe (the list would jump back to the one-card limit).
  bool _dragging = false;

  CarouselController get _controller => widget.scroll.controller;

  bool get _swiping => !_dragging && _looksLikeSwipe;

  /// Young, and (past its first moments) fast.
  bool get _looksLikeSwipe {
    const window = FocusCarouselStepper.swipeWindow;
    if (_elapsed >= window) return false;
    final ms = _elapsed.inMicroseconds / 1000;
    if (ms < 40) return true;
    return _travel.abs() / ms * 1000 >= FocusCarouselStepper.swipeSpeed;
  }

  void _onStart(DragStartDetails details) {
    _watch
      ..reset()
      ..start();
    _startStamp = details.sourceTimeStamp;
    _elapsed = Duration.zero;
    _travel = 0;
    _dragging = false;
    _from = widget.scroll.position.round();
    if (!_controller.hasClients) return;
    ScrollStartNotification(
      metrics: _controller.position.copyWith(),
      context: context,
      dragDetails: details,
    ).dispatch(context);
  }

  void _onUpdate(DragUpdateDetails details) {
    if (!_controller.hasClients) return;
    final position = _controller.position;
    final moved = -(details.primaryDelta ?? 0);
    final stamp = details.sourceTimeStamp;
    final start = _startStamp;
    _elapsed = stamp != null && start != null ? stamp - start : _watch.elapsed;
    _travel += moved;
    if (!_looksLikeSwipe) _dragging = true;
    final wanted = position.pixels + moved;
    var target = wanted.clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if (_swiping) {
      final lead = widget.scroll.unit * FocusCarouselStepper.swipeLead;
      target = target.clamp(
        _from * widget.scroll.unit - lead,
        _from * widget.scroll.unit + lead,
      );
    }
    if (wanted < position.minScrollExtent && moved < 0) {
      OverscrollNotification(
        metrics: position.copyWith(),
        context: context,
        overscroll: wanted - target,
        dragDetails: details,
      ).dispatch(context);
    }
    if (target != position.pixels) _controller.jumpTo(target);
  }

  void _onEnd(DragEndDetails details) {
    _watch.stop();
    final velocity = -(details.primaryVelocity ?? 0);
    final at = widget.scroll.position;
    final fast = velocity.abs() >= FocusCarouselStepper.flingVelocity;
    const swipe = FocusCarouselStepper.swipeGlide;
    final far = _travel.abs() >= FocusCarouselStepper.swipeDistance;
    if (_swiping && (fast || far)) {
      final up = fast ? velocity > 0 : _travel > 0;
      _glideTo(_from + (up ? 1 : -1), swipe);
    } else if (velocity >= FocusCarouselStepper.flingVelocity) {
      _glideTo(at.floor() + 1, swipe);
    } else if (velocity <= -FocusCarouselStepper.flingVelocity) {
      _glideTo(at.ceil() - 1, swipe);
    } else {
      _glideTo(at.round(), FocusCarouselStepper.settleGlide);
    }
  }

  void _glideTo(int index, Duration duration) {
    final last = widget.itemCount - 1;
    if (!mounted || last < 0 || !_controller.hasClients) return;
    final card = index.clamp(0, last);
    if ((widget.scroll.position - card).abs() < .01) return;
    widget.scroll.focus(
      card,
      instant: MediaQuery.disableAnimationsOf(context),
      duration: duration,
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onVerticalDragStart: _onStart,
      onVerticalDragUpdate: _onUpdate,
      onVerticalDragEnd: _onEnd,
      onVerticalDragCancel: () => _glideTo(
        widget.scroll.position.round(),
        FocusCarouselStepper.settleGlide,
      ),
      child: ScrollConfiguration(
        behavior: const FocusCarouselDragLock(),
        child: widget.child,
      ),
    );
  }
}
