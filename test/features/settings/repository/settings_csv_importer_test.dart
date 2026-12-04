import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linkvault/core/database/app_database.dart';
import 'package:linkvault/features/settings/repository/settings_csv_importer.dart';
import 'package:linkvault/features/settings/repository/settings_repository.dart';

void main() {
  late AppDatabase database;
  late SettingsCsvImporter importer;
  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    importer = SettingsCsvImporter(database);
  });
  tearDown(() => database.close());

  test(
    'reimports its own export with tags, archive state and quoted fields',
    () async {
      final link = await database
          .into(database.links)
          .insert(
            LinksCompanion.insert(
              title: 'A "quoted", title',
              url: 'https://example.com',
              domain: 'example.com',
              description: const Value('First line\r\nSecond line'),
              isArchived: const Value(true),
              status: const Value('archived'),
            ),
          );
      final tag = await database
          .into(database.tags)
          .insert(TagsCompanion.insert(name: 'READING'));
      await database
          .into(database.linkTags)
          .insert(LinkTagsCompanion.insert(linkId: link, tagId: tag));
      final csv = await DriftSettingsRepository(database).exportLinksCsv();
      await DriftSettingsRepository(database).eraseAllData();
      final result = await importer.import(csv);
      expect(result, (imported: 1, skipped: 0));
      final imported = await database.select(database.links).getSingle();
      expect(imported.title, 'A "quoted", title');
      expect(imported.description, 'First line\r\nSecond line');
      expect(imported.isArchived, isTrue);
      expect(imported.status, 'archived');
      expect(
        (await database.select(database.tags).get()).single.name,
        'READING',
      );
      expect(
        (await database.select(database.linkTags).get()).single.linkId,
        imported.id,
      );
      expect(
        await database.customSelect('SELECT * FROM link_search').get(),
        hasLength(1),
      );
      expect(await importer.import(csv), (imported: 0, skipped: 1));
    },
  );

  test(
    'recognizes BOM and Windows exports and skips normalized duplicates',
    () async {
      final csv =
          '\uFEFFurl,title,description,tags,is_archived\r\n'
          '"https://www.example.com/read/?utm_source=csv","001","A, B","one|TWO|one","false"\r\n'
          '"https://example.com/read","Duplicate","","","false"\r\n';
      expect(await importer.import(csv), (imported: 1, skipped: 1));
      final link = await database.select(database.links).getSingle();
      expect(link.title, '001');
      expect(link.normalizedUrl, 'https://example.com/read');
      expect((await database.select(database.tags).get()).map((v) => v.name), [
        'ONE',
        'TWO',
      ]);
    },
  );

  test('rejects invalid rows before inserting any bookmarks', () async {
    for (final csv in [
      'url,title\nhttps://example.com,Valid\n"bad url",Invalid',
      'url,title\nhttps://example.com,Valid\n"https://other.com","Unclosed',
      'url,is_archived\nhttps://example.com,maybe',
      'title\nMissing URL',
    ]) {
      await expectLater(importer.import(csv), throwsFormatException);
      expect(await database.select(database.links).get(), isEmpty);
      expect(await database.select(database.tags).get(), isEmpty);
    }
  });

  test(
    'existing link details and collection memberships survive reimport',
    () async {
      await importer.import('url,title\nhttps://example.com,Original');
      final link = await database.select(database.links).getSingle();
      final collection = await database
          .into(database.collections)
          .insert(
            CollectionsCompanion.insert(title: 'Keep me', type: 'PRIVATE'),
          );
      await database
          .into(database.collectionLinks)
          .insert(
            CollectionLinksCompanion.insert(
              collectionId: collection,
              linkId: link.id,
            ),
          );
      final csv = await DriftSettingsRepository(database).exportLinksCsv();
      expect(await importer.import(csv), (imported: 0, skipped: 1));
      expect(
        (await database.select(database.links).get()).single.title,
        'Original',
      );
      expect(
        await database.select(database.collectionLinks).get(),
        hasLength(1),
      );
    },
  );
}
