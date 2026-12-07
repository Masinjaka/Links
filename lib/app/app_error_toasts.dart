import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

import 'package:linkvault/app/app_router.dart';
import 'package:linkvault/core/errors/app_error_classifier.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/errors/app_error_message.dart';
import 'package:linkvault/shared/presentation/widgets/app_toaster.dart';

/// Shows a friendly toast for errors no screen caught: failed async work
/// and exceptions thrown by taps. Errors are still reported as before;
/// layout and painting errors stay in the log only.
void installErrorToasts() {
  final previousZone = PlatformDispatcher.instance.onError;
  PlatformDispatcher.instance.onError = (error, stack) {
    _toast(error);
    return previousZone?.call(error, stack) ?? false;
  };
  final previousFlutter = FlutterError.onError;
  FlutterError.onError = (details) {
    previousFlutter?.call(details);
    if (details.library?.startsWith('gesture') ?? false) {
      _toast(details.exception);
    }
  };
}

void _toast(Object error) {
  final kind = classifyAppError(error);
  if (kind == null) return;
  // Errors can arrive mid-build; the overlay changes after the frame.
  SchedulerBinding.instance
    ..addPostFrameCallback((_) {
      final context = rootNavigatorKey.currentContext;
      final overlay = rootNavigatorKey.currentState?.overlay;
      if (context == null || overlay == null) return;
      AppToaster.show(
        overlay,
        appErrorMessage(linkVaultLocalizationsOf(context), kind),
        tone: AppToastTone.error,
      );
    })
    ..scheduleFrame();
}
