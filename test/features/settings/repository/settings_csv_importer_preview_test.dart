import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/core/database/app_database.dart';
import 'package:linkvault/features/settings/repository/settings_csv_importer.dart';

void main() {
  late AppDatabase database;

  setUp(() => database = AppDatabase(NativeDatabase.memory()));
  tearDown(() => database.close());

  test('queues a preview fetch for each imported link', () async {
    await SettingsCsvImporter(
      database,
    ).import('url,title\nhttps://example.com/a,A\nhttps://example.com/b,B\n');

    final links = await database.select(database.links).get();
    final tasks = await database.select(database.pendingTasks).get();
    expect(links.map((link) => link.metadataStatus), ['pending', 'pending']);
    expect(tasks.map((task) => task.taskType), [
      'fetchPreview',
      'fetchPreview',
    ]);
    expect(
      tasks.map((task) => task.bookmarkId).toSet(),
      links.map((link) => link.id).toSet(),
    );
  });

  test('skipped duplicates queue nothing', () async {
    final importer = SettingsCsvImporter(database);
    await importer.import('url\nhttps://example.com/a\n');
    await importer.import('url\nhttps://example.com/a\n');

    expect(await database.select(database.pendingTasks).get(), hasLength(1));
  });
}
