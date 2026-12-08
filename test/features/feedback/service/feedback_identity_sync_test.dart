import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linkvault/core/database/app_database.dart';
import 'package:linkvault/features/cloud_sync/repository/drift_sync_store.dart';
import 'package:linkvault/features/cloud_sync/service/cloud_sync_controller.dart';
import 'package:linkvault/features/cloud_sync/service/library_sync_engine.dart';
import 'package:linkvault/features/feedback/service/feedback_identity_sync.dart';
import '../../cloud_sync/support/fake_cloud_auth_repository.dart';
import '../../cloud_sync/support/memory_cloud_store.dart';
import '../support/recording_feedback_widget.dart';

void main() {
  late AppDatabase database;
  late FakeCloudAuthRepository auth;
  late CloudSyncController controller;
  late RecordingFeedbackWidget widget;
  late FeedbackIdentitySync sync;
  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    final local = DriftSyncStore(database);
    auth = FakeCloudAuthRepository();
    controller = CloudSyncController(
      auth,
      local,
      LibrarySyncEngine(local, MemoryCloudStore()),
      () {},
    );
    widget = RecordingFeedbackWidget();
    sync = FeedbackIdentitySync(controller, widget);
  });
  tearDown(() async {
    sync.dispose();
    controller.dispose();
    await database.close();
  });

  test('stays anonymous while nobody is signed in', () async {
    auth.signedOut = true;
    await controller.start();
    expect(widget.calls, isEmpty);
  });

  test('identifies a restored session once', () async {
    await controller.start();
    await controller.sync();
    expect(widget.calls, ['identify:owner']);
    expect(widget.lastUser?.email, 'reader@example.com');
  });

  test('identifies after sign-in and logs out after sign-out', () async {
    auth.signedOut = true;
    await controller.start();
    await controller.requestCode('reader@example.com');
    await controller.confirmCode('123456');
    expect(widget.calls, ['identify:owner']);
    await controller.signOut();
    expect(widget.calls, ['identify:owner', 'logout']);
  });
}
