import 'package:linkvault/features/feedback/domain/feedback_user.dart';
import 'package:linkvault/features/feedback/repository/feedback_widget.dart';

/// Records the calls the app makes to the feedback widget.
class RecordingFeedbackWidget implements FeedbackWidget {
  final calls = <String>[];
  FeedbackUser? lastUser;

  @override
  void identify(FeedbackUser user) {
    lastUser = user;
    calls.add('identify:${user.id}');
  }

  @override
  void logout() => calls.add('logout');

  @override
  void open() => calls.add('open');
}
