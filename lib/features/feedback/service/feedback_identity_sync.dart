import 'package:linkvault/features/cloud_sync/service/cloud_sync_controller.dart';
import 'package:linkvault/features/feedback/domain/feedback_user.dart';
import 'package:linkvault/features/feedback/repository/feedback_widget.dart';

/// Keeps the feedback widget's visitor in step with the cloud account.
class FeedbackIdentitySync {
  FeedbackIdentitySync(this._controller, this._widget) {
    _controller.addListener(_update);
    _update();
  }

  final CloudSyncController _controller;
  final FeedbackWidget _widget;
  FeedbackUser? _identified;

  void _update() {
    final account = _controller.verified ? _controller.user : null;
    final user = account == null
        ? null
        : FeedbackUser(
            id: account.$id,
            email: account.email,
            name: account.name,
          );
    if (user == _identified) return;
    if (user == null) {
      _widget.logout();
    } else {
      _widget.identify(user);
    }
    _identified = user;
  }

  void dispose() => _controller.removeListener(_update);
}
