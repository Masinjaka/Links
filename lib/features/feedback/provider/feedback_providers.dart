import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linkvault/features/cloud_sync/provider/cloud_sync_providers.dart';
import 'package:linkvault/features/feedback/repository/feedback_widget.dart';
import 'package:linkvault/features/feedback/service/feedback_identity_sync.dart';

final feedbackWidgetProvider = Provider<FeedbackWidget>(
  (ref) => FeedbackWidget(),
);

/// Identifies the signed-in user to the UserJot feedback widget.
final feedbackIdentityProvider = Provider<FeedbackIdentitySync?>((ref) {
  final controller = ref.watch(cloudSyncProvider);
  if (controller == null) return null;
  final sync = FeedbackIdentitySync(
    controller,
    ref.watch(feedbackWidgetProvider),
  );
  ref.onDispose(sync.dispose);
  return sync;
});
