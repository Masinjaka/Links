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

  test(
    'relationships survive different local IDs and imported links are searchable',
    () async {
      final source = AppDatabase(NativeDatabase.memory());
      final target = AppDatabase(NativeDatabase.memory());
      addTearDown(source.close);
      addTearDown(target.close);
      final linkId = await source
          .into(source.links)
          .insert(
            LinksCompanion.insert(
              title: 'Searchable article',
              url: 'https://example.com',
              domain: 'example.com',
              offlineStatus: const Value('available'),
            ),
          );
      final collectionId = await source
          .into(source.collections)
          .insert(
            CollectionsCompanion.insert(title: 'Reading', type: 'PRIVATE'),
          );
      final tagId = await source
          .into(source.tags)
          .insert(TagsCompanion.insert(name: 'READ'));
      await source
          .into(source.linkTags)
          .insert(LinkTagsCompanion.insert(linkId: linkId, tagId: tagId));
      await source
          .into(source.collectionLinks)
          .insert(
            CollectionLinksCompanion.insert(
              collectionId: collectionId,
              linkId: linkId,
            ),
          );
      await target
          .into(target.links)
          .insert(
            LinksCompanion.insert(
              title: 'Other',
              url: 'https://other.com',
              domain: 'other.com',
            ),
          );
      await target
          .into(target.collections)
          .insert(CollectionsCompanion.insert(title: 'Other', type: 'PRIVATE'));
      final remote = MemoryCloudStore();
      await LibrarySyncEngine(DriftSyncStore(source), remote).sync('owner');
      await LibrarySyncEngine(DriftSyncStore(target), remote).sync('owner');
      final imported = await (target.select(
        target.links,
      )..where((t) => t.url.equals('https://example.com'))).getSingle();
      final collection = await (target.select(
        target.collections,
      )..where((t) => t.title.equals('Reading'))).getSingle();
      expect(imported.id, isNot(linkId));
      expect(imported.offlineStatus, 'unavailable');
      expect(
        (await target.select(target.linkTags).get()).single.linkId,
        imported.id,
      );
      final membership =
          (await target.select(target.collectionLinks).get()).single;
      expect(membership.linkId, imported.id);
      expect(membership.collectionId, collection.id);
      expect(
        await target
            .customSelect(
              'SELECT * FROM link_search WHERE bookmark_id = ?',
              variables: [Variable(imported.id)],
            )
            .get(),
        hasLength(1),
      );
      final writes = remote.writes;
      await LibrarySyncEngine(DriftSyncStore(target), remote).sync('owner');
      expect(remote.writes, writes);
    },
  );

  test('journal and account binding never become synced preferences', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final store = DriftSyncStore(database);
    await store.preferences.writeString('cloud_owner', 'owner');
    await store.saveBaseline({'some': 'record'});
    await store.preferences.writeString('language', 'french');
    expect(await store.snapshot(), {'preference:language': '"french"'});
    expect(await DriftSyncStore(database).baseline(), {'some': 'record'});
  });
}
