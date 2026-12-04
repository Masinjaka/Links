import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linkvault/core/database/app_database.dart';
import 'package:linkvault/features/cloud_sync/repository/drift_sync_store.dart';
import 'package:linkvault/features/cloud_sync/service/library_sync_engine.dart';
import '../support/memory_cloud_store.dart';

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  tearDownAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = false);
  late AppDatabase first;
  late AppDatabase second;
  late DriftSyncStore local;
  late MemoryCloudStore remote;
  late LibrarySyncEngine engine;

  setUp(() async {
    first = AppDatabase(NativeDatabase.memory());
    second = AppDatabase(NativeDatabase.memory());
    local = DriftSyncStore(first);
    remote = MemoryCloudStore();
    engine = LibrarySyncEngine(local, remote);
    await first
        .into(first.links)
        .insert(
          LinksCompanion.insert(
            title: 'A bookmark',
            url: 'https://example.com',
            domain: 'example.com',
          ),
        );
  });
  tearDown(() async {
    await first.close();
    await second.close();
  });

  test(
    'two devices round trip links and preferences without repeated writes',
    () async {
      await local.preferences.writeString('theme', 'dark');
      await engine.sync('owner');
      final other = DriftSyncStore(second);
      await LibrarySyncEngine(other, remote).sync('owner');
      expect(
        (await second.select(second.links).get()).single.title,
        'A bookmark',
      );
      expect(await other.preferences.readString('theme'), 'dark');
      final writes = remote.writes;
      await engine.sync('owner');
      await LibrarySyncEngine(other, remote).sync('owner');
      expect(remote.writes, writes);
    },
  );

  test(
    'offline edits survive restart and retry without advancing the baseline',
    () async {
      await engine.sync('owner');
      final baseline = await local.baseline();
      await first
          .update(first.links)
          .write(const LinksCompanion(note: Value('offline note')));
      remote.fail = true;
      await expectLater(engine.sync('owner'), throwsException);
      expect(await local.baseline(), baseline);
      remote.fail = false;
      await LibrarySyncEngine(DriftSyncStore(first), remote).sync('owner');
      expect(
        remote.records['link:https://example.com'],
        contains('offline note'),
      );
    },
  );

  test('permanent deletion reaches a device that was offline', () async {
    await engine.sync('owner');
    final other = LibrarySyncEngine(DriftSyncStore(second), remote);
    await other.sync('owner');
    await first.delete(first.links).go();
    await engine.sync('owner');
    expect(remote.records['link:https://example.com'], 'null');
    await other.sync('owner');
    expect(await second.select(second.links).get(), isEmpty);
    final writes = remote.writes;
    await other.sync('owner');
    expect(remote.writes, writes);
  });

  test('local unsynced edits win concurrent remote conflicts', () async {
    await engine.sync('owner');
    final other = LibrarySyncEngine(DriftSyncStore(second), remote);
    await other.sync('owner');
    await second
        .update(second.links)
        .write(const LinksCompanion(note: Value('remote')));
    await other.sync('owner');
    await first
        .update(first.links)
        .write(const LinksCompanion(note: Value('local')));
    await engine.sync('owner');
    await other.sync('owner');
    expect((await second.select(second.links).get()).single.note, 'local');
  });

  test(
    'editing during a network request is retained for the next sync',
    () async {
      await engine.sync('owner');
      final other = LibrarySyncEngine(DriftSyncStore(second), remote);
      await other.sync('owner');
      await second
          .update(second.links)
          .write(const LinksCompanion(note: Value('remote')));
      await other.sync('owner');
      remote.onRead = () async {
        await first
            .update(first.links)
            .write(const LinksCompanion(note: Value('typed while syncing')));
      };
      await engine.sync('owner');
      expect(
        (await first.select(first.links).get()).single.note,
        'typed while syncing',
      );
      remote.onRead = null;
      await engine.sync('owner');
      expect(
        remote.records['link:https://example.com'],
        contains('typed while syncing'),
      );
    },
  );
}
