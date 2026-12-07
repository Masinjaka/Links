import 'dart:async';

import 'package:flutter/material.dart';

import 'package:linkvault/shared/presentation/errors/app_error_message.dart';
import 'package:linkvault/shared/presentation/widgets/app_toast.dart';
import 'package:linkvault/shared/presentation/widgets/app_toast_entry.dart';

export 'package:linkvault/shared/presentation/widgets/app_toast.dart'
    show AppToastTone;

/// Shows [message] as a toast on the app's top overlay, so it stays visible
/// over bottom sheets and dialogs. With [actionLabel] it carries a button
/// (such as Undo); the result says whether it was tapped before the toast
/// closed or was replaced.
Future<bool> showAppToast(
  BuildContext context,
  String message, {
  AppToastTone tone = AppToastTone.info,
  String? actionLabel,
}) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return Future.value(false);
  return AppToaster.show(
    overlay,
    message,
    tone: tone,
    actionLabel: actionLabel,
  );
}

/// Shows the friendly message for [error] as an error toast.
void showErrorToast(BuildContext context, Object error) => showAppToast(
  context,
  errorMessageOf(context, error),
  tone: AppToastTone.error,
);

/// Keeps one toast on screen at a time: a new one replaces the current
/// one, and the same message repeated while it shows is ignored.
abstract final class AppToaster {
  static OverlayEntry? _entry;
  static OverlayState? _overlay;
  static String? _message;
  static Completer<bool>? _closed;

  static Future<bool> show(
    OverlayState overlay,
    String message, {
    AppToastTone tone = AppToastTone.info,
    String? actionLabel,
  }) {
    final showing = _entry != null && identical(_overlay, overlay);
    if (showing && overlay.mounted && _message == message) {
      return Future.value(false);
    }
    _remove(byAction: false);
    final closed = Completer<bool>();
    // One key per toast: rebuilds (a theme change) keep its state.
    final key = UniqueKey();
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => AppToastEntry(
        key: key,
        message: message,
        tone: tone,
        actionLabel: actionLabel,
        // An action deserves a little longer to be reached.
        duration: Duration(seconds: actionLabel == null ? 4 : 6),
        onClosed: (byAction) {
          if (identical(_entry, entry)) _remove(byAction: byAction);
        },
      ),
    );
    _entry = entry;
    _overlay = overlay;
    _message = message;
    _closed = closed;
    overlay.insert(entry);
    return closed.future;
  }

  static void _remove({required bool byAction}) {
    final entry = _entry;
    final closed = _closed;
    _entry = null;
    _overlay = null;
    _message = null;
    _closed = null;
    if (entry != null && entry.mounted) entry.remove();
    if (closed != null && !closed.isCompleted) closed.complete(byAction);
  }
}
