import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linkvault/core/database/app_database.dart';
import 'package:linkvault/features/cloud_sync/repository/drift_sync_store.dart';
import 'package:linkvault/features/cloud_sync/service/cloud_sync_controller.dart';
import 'package:linkvault/features/cloud_sync/service/library_sync_engine.dart';
import '../support/fake_cloud_auth_repository.dart';
import '../support/memory_cloud_store.dart';

void main() {
  late AppDatabase database;
  late DriftSyncStore local;
  late MemoryCloudStore remote;
  late FakeCloudAuthRepository auth;
  late CloudSyncController controller;
  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    local = DriftSyncStore(database);
    remote = MemoryCloudStore();
    auth = FakeCloudAuthRepository();
    controller = CloudSyncController(
      auth,
      local,
      LibrarySyncEngine(local, remote),
      () {},
    );
  });
  tearDown(() async {
    controller.dispose();
    await database.close();
  });

  test('sign-in only opens a session and syncs after a valid code', () async {
    auth.signedOut = true;
    await local.preferences.writeString('theme', 'dark');
    await controller.requestCode('owner@example.com');
    expect(auth.messages, 1);
    expect(controller.user, isNull);
    expect(await auth.currentUser(), isNull);
    await controller.confirmCode('111111');
    await controller.sync();
    expect(controller.error, isNotNull);
    expect(remote.records, isEmpty);
    expect(await local.preferences.readString('cloud_owner'), isNull);
    await controller.requestCode('owner@example.com');
    expect(auth.messages, 2);
    await controller.confirmCode('123456');
    expect(controller.error, isNull);
    expect(controller.verified, isTrue);
    expect(remote.records['preference:theme'], '"dark"');
  });

  test('restores a saved session after starting offline', () async {
    await local.preferences.writeString('theme', 'dark');
    auth.offline = true;
    await controller.start();
    expect(controller.user, isNull);
    auth.offline = false;
    await controller.sync();
    expect(controller.user?.$id, 'owner');
    expect(remote.records['preference:theme'], '"dark"');
    expect(controller.error, isNull);
  });

  test('another account adopts and merges the whole local library', () async {
    await local.preferences.writeString('cloud_owner', 'original');
    await local.preferences.writeString('theme', 'dark');
    await local.saveBaseline({'preference:theme': '"dark"'});
    await controller.requestCode('another@example.com');
    await controller.confirmCode('123456');
    expect(controller.user?.$id, 'owner');
    expect(controller.error, isNull);
    expect(remote.records['preference:theme'], '"dark"');
    expect(await local.preferences.readString('cloud_owner'), 'owner');
  });

  test('signing out retains local data and stops further uploads', () async {
    await controller.requestCode('owner@example.com');
    await controller.confirmCode('123456');
    await controller.signOut();
    await local.preferences.writeString('theme', 'dark');
    await controller.sync();
    expect(remote.records, isEmpty);
    expect(await local.preferences.readString('theme'), 'dark');
    expect(await local.preferences.readString('cloud_owner'), 'owner');
  });
}
