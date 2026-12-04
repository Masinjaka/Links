import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/core/database/app_database.dart';
import 'package:linkvault/features/add_link/repository/drift_add_link_repository.dart';
import 'package:linkvault/features/collections/repository/drift_collections_repository.dart';
import 'package:linkvault/features/feed/repository/link_entities.dart';
import 'package:linkvault/features/settings/repository/settings_repository.dart';

void main() {
  test('library summary counts links, collections, tags and archive', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final links = DriftAddLinkRepository(database);
    final collections = DriftCollectionsRepository(database);
    final settings = DriftSettingsRepository(database);

    await links.create(const LinkDraft(url: 'a.example', tags: ['DESIGN']));
    await links.create(const LinkDraft(url: 'b.example', tags: ['CULTURE']));
    await links.create(const LinkDraft(url: 'c.example'));
    await collections.create('Work', 'General', 'code', tagName: 'design');
    await collections.create('Old', 'General', 'code', tagName: 'DEVELOPMENT');

    final archivedLink = (await database.select(database.links).get()).last;
    await (database.update(database.links)
          ..where((row) => row.id.equals(archivedLink.id)))
        .write(const LinksCompanion(status: Value('archived')));
    final oldCollection =
        (await database.select(database.collections).get()).last;
    await (database.update(database.collections)
          ..where((row) => row.id.equals(oldCollection.id)))
        .write(const CollectionsCompanion(isArchived: Value(true)));

    final summary = await settings.watchLibrarySummary().first;
    expect(summary.links, 2);
    expect(summary.collections, 1);
    expect(summary.tags, 3);
    expect(summary.archived, 2);
  });

  test('an empty library counts nothing', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);

    final summary = await DriftSettingsRepository(
      database,
    ).watchLibrarySummary().first;
    expect(summary.links, 0);
    expect(summary.collections, 0);
    expect(summary.tags, 0);
    expect(summary.archived, 0);
  });
}
