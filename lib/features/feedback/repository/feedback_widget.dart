import 'package:linkvault/features/feedback/domain/feedback_user.dart';

import 'feedback_widget_stub.dart'
    if (dart.library.js_interop) 'feedback_widget_web.dart';

/// The UserJot widget loaded by `web/index.html`. A no-op off the web.
abstract interface class FeedbackWidget {
  factory FeedbackWidget() = PlatformFeedbackWidget;

  void identify(FeedbackUser user);
  void logout();

  /// Opens the feedback board (web only: native builds use `FeedbackPage`).
  void open();
}
