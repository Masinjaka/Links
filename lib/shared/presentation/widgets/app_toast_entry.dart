import 'dart:async';

import 'package:flutter/material.dart';

import 'package:linkvault/shared/presentation/widgets/app_toast.dart';

/// An [AppToast] placed under the status bar: it slides in, stays for
/// [duration] (or until tapped) and slides out, then calls [onClosed]
/// with whether its action was tapped.
class AppToastEntry extends StatefulWidget {
  const AppToastEntry({
    super.key,
    required this.message,
    required this.tone,
    required this.onClosed,
    this.actionLabel,
    this.duration = const Duration(seconds: 4),
  });

  final String message;
  final AppToastTone tone;
  final ValueChanged<bool> onClosed;
  final String? actionLabel;
  final Duration duration;

  @override
  State<AppToastEntry> createState() => AppToastEntryState();
}

class AppToastEntryState extends State<AppToastEntry>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
    reverseDuration: const Duration(milliseconds: 180),
  );
  late final _curve = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );
  Timer? _timer;
  var _closing = false;

  @override
  void initState() {
    super.initState();
    _controller.forward();
    _timer = Timer(widget.duration, close);
  }

  @override
  void dispose() {
    // Removed without closing (the overlay went away): still report it,
    // after this frame's teardown.
    if (!_closing) {
      final onClosed = widget.onClosed;
      scheduleMicrotask(() => onClosed(false));
    }
    _timer?.cancel();
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  /// Slides the toast out, then removes it.
  Future<void> close({bool byAction = false}) async {
    if (_closing) return;
    _closing = true;
    _timer?.cancel();
    if (mounted) await _controller.reverse();
    widget.onClosed(byAction);
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top + 8;
    return Positioned(
      top: top,
      left: 16,
      right: 16,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: FadeTransition(
            opacity: _curve,
            child: SlideTransition(
              position: Tween(
                begin: const Offset(0, -.4),
                end: Offset.zero,
              ).animate(_curve),
              child: AppToast(
                message: widget.message,
                tone: widget.tone,
                onDismiss: close,
                actionLabel: widget.actionLabel,
                onAction: () => close(byAction: true),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
