import 'dart:js_interop';

import 'package:flutter/foundation.dart';
import 'package:linkvault/features/feedback/domain/feedback_user.dart';
import 'feedback_widget.dart';

@JS('uj')
external _UserJot? get _userJot;

extension type _UserJot(JSObject _) implements JSObject {
  external JSAny? identify(JSAny payload);
  external JSAny? logout();
  external JSAny? open(JSAny target);
}

/// Calls `window.uj`, which queues calls until the SDK script has loaded.
class PlatformFeedbackWidget implements FeedbackWidget {
  @override
  void identify(FeedbackUser user) {
    _settle(_userJot?.identify(user.toIdentifyPayload().jsify()!));
  }

  @override
  void logout() => _settle(_userJot?.logout());

  @override
  void open() => _settle(_userJot?.open({'to': 'feedback'}.jsify()!));

  /// Once loaded, the SDK returns promises: log failures, never throw.
  void _settle(JSAny? result) {
    if (result == null || !result.isA<JSPromise>()) return;
    (result as JSPromise).toDart.catchError((Object error) {
      debugPrint('UserJot call failed: $error');
      return null;
    });
  }
}
