import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:linkvault/core/database/app_database.dart';
import 'package:linkvault/features/settings/repository/app_preference_store.dart';
import 'local_sync_store.dart';
import 'sync_record_writer.dart';

class DriftSyncStore implements LocalSyncStore {
  DriftSyncStore(this.database);
  final AppDatabase database;
  static const preferenceKeys = {'theme', 'accent', 'language'};

  /// Tables whose changes are synced to the cloud.
  static const syncedTables = {
    'links',
    'collections',
    'link_tags',
    'collection_links',
    'tags',
    'setting_items',
  };
  AppPreferenceStore get preferences => DriftAppPreferenceStore(database);

  @override
  Future<Map<String, String>> baseline() async {
    final value = await preferences.readString('cloud_baseline');
    return value == null
        ? {}
        : Map<String, String>.from(jsonDecode(value) as Map);
  }

  @override
  Future<void> saveBaseline(Map<String, String> records) async {
    final previous = await baseline();
    if (previous.length == records.length &&
        records.entries.every((e) => previous[e.key] == e.value)) {
      return;
    }
    await preferences.writeString('cloud_baseline', jsonEncode(records));
  }

  @override
  Future<Map<String, String>> snapshot() => database.transaction(() async {
    final links = await database.select(database.links).get();
    final tags = {
      for (final tag in await database.select(database.tags).get())
        tag.id: tag.name,
    };
    final collections = await database.select(database.collections).get();
    final titles = {for (final item in collections) item.id: item.title};
    final linkTags = <int, List<String>>{};
    for (final relation in await database.select(database.linkTags).get()) {
      (linkTags[relation.linkId] ??= []).add(tags[relation.tagId]!);
    }
    final linkCollections = <int, List<String>>{};
    for (final relation
        in await database.select(database.collectionLinks).get()) {
      (linkCollections[relation.linkId] ??= []).add(
        titles[relation.collectionId]!,
      );
    }
    return {
      for (final collection in collections)
        'collection:${collection.title}': jsonEncode(
          collection.toJson()..remove('id'),
        ),
      for (final link in links)
        'link:${link.url}': jsonEncode({
          ...(link.toJson()
            ..remove('id')
            ..remove('offlineStatus')),
          'tags': (linkTags[link.id] ?? [])..sort(),
          'collections': (linkCollections[link.id] ?? [])..sort(),
        }),
      for (final item
          in await (database.select(database.settingItems)..where(
                (t) =>
                    t.kind.equals('preference') & t.title.isIn(preferenceKeys),
              ))
              .get())
        'preference:${item.title}': jsonEncode(item.subtitle),
    };
  });

  @override
  Future<void> apply(
    Map<String, String> records,
    Map<String, String> expected,
  ) => database.transaction(() async {
    final current = await snapshot();
    final writer = SyncRecordWriter(database);
    // Create collections before applying their bookmark memberships.
    final keys = records.keys.toList()..sort();
    for (final key in keys) {
      if (current[key] != expected[key] || current[key] == records[key]) {
        continue;
      }
      await writer.write(key, records[key]!);
    }
  });
}
