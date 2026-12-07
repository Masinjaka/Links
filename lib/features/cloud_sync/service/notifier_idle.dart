import 'dart:async';

import 'package:flutter/foundation.dart';

/// Completes once [isIdle] holds, checking each time [notifier] notifies.
Future<void> whenIdle(ChangeNotifier notifier, bool Function() isIdle) {
  if (isIdle()) return Future.value();
  final idle = Completer<void>();
  void check() {
    if (!isIdle() || idle.isCompleted) return;
    notifier.removeListener(check);
    idle.complete();
  }

  notifier.addListener(check);
  return idle.future;
}
