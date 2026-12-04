import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linkvault/core/database/app_database.dart';
import 'package:linkvault/features/cloud_sync/repository/drift_sync_store.dart';
import 'package:linkvault/features/cloud_sync/service/cloud_sync_controller.dart';
import 'package:linkvault/features/cloud_sync/service/library_sync_engine.dart';

import '../support/fake_cloud_auth_repository.dart';
import '../support/memory_cloud_store.dart';
import '../support/offline_library_fixture.dart';

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  tearDownAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = false);

  late Directory directory;
  late AppDatabase database;
  late DriftSyncStore local;
  late MemoryCloudStore cloud;
  late CloudSyncController controller;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('rohy-guest-library-');
    final file = File('${directory.path}/library.sqlite');
    final guestDatabase = AppDatabase(NativeDatabase(file));
    await OfflineLibraryFixture().populate(guestDatabase);
    await guestDatabase.close();
    // Simulate reopening an installation used offline for a long time.
    database = AppDatabase(NativeDatabase(file));
    local = DriftSyncStore(database);
    cloud = MemoryCloudStore();
    controller = CloudSyncController(
      FakeCloudAuthRepository()..signedOut = true,
      local,
      LibrarySyncEngine(local, cloud),
      () {},
    );
  });
  tearDown(() async {
    controller.dispose();
    await database.close();
    await directory.delete(recursive: true);
  });

  test(
    'first sign-in automatically uploads the complete persisted guest library',
    () async {
      final before = await local.snapshot();
      expect(await local.baseline(), isEmpty);
      expect(await local.preferences.readString('cloud_owner'), isNull);
      final existingKey = 'link:https://existing.example';
      cloud.records[existingKey] = jsonEncode({
        ...jsonDecode(before['link:https://offline.example/article/0']!) as Map,
        'url': 'https://existing.example',
        'title': 'Already in the account',
        'tags': <String>[],
        'collections': <String>[],
      });
      await controller.start();
      await controller.requestCode('owner@example.com');
      expect(cloud.writes, 0);
      await controller.confirmCode('123456');

      expect(controller.error, isNull);
      expect(controller.lastSynced, isNotNull);
      for (final record in before.entries) {
        expect(cloud.records[record.key], record.value, reason: record.key);
      }
      expect(cloud.records[existingKey], contains('Already in the account'));
      expect(await database.select(database.links).get(), hasLength(126));
      expect(await database.select(database.collections).get(), hasLength(12));

      final second = AppDatabase(NativeDatabase.memory());
      addTearDown(second.close);
      await LibrarySyncEngine(DriftSyncStore(second), cloud).sync('owner');
      expect(await second.select(second.links).get(), hasLength(126));
      expect(await second.select(second.collections).get(), hasLength(12));
      expect(await second.select(second.collectionLinks).get(), hasLength(125));
      expect(await second.select(second.linkTags).get(), hasLength(125));
      final writes = cloud.writes;
      await controller.sync();
      expect(cloud.writes, writes);
    },
  );

  test(
    'an interrupted first upload resumes when the saved session is restored',
    () async {
      final before = await local.snapshot();
      cloud.failAfterWrites = 3;
      await controller.requestCode('owner@example.com');
      await controller.confirmCode('123456');
      expect(controller.error, isNotNull);
      expect(await local.baseline(), isEmpty);
      expect(await local.snapshot(), before);
      expect(cloud.records, hasLength(3));

      controller.dispose();
      cloud.failAfterWrites = null;
      controller = CloudSyncController(
        FakeCloudAuthRepository(),
        local,
        LibrarySyncEngine(local, cloud),
        () {},
      );
      await controller.start();
      expect(controller.error, isNull);
      expect(cloud.records, before);
      expect(cloud.writes, before.length);
      expect(await local.snapshot(), before);
    },
  );
}
