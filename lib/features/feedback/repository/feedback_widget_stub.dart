import 'package:linkvault/features/feedback/domain/feedback_user.dart';
import 'feedback_widget.dart';

/// Native builds have no UserJot widget.
class PlatformFeedbackWidget implements FeedbackWidget {
  @override
  void identify(FeedbackUser user) {}

  @override
  void logout() {}

  @override
  void open() {}
}
