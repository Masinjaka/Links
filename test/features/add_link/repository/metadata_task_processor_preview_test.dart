import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/core/database/app_database.dart';
import 'package:linkvault/features/add_link/repository/add_link_metadata_repository.dart';
import 'package:linkvault/features/add_link/repository/metadata_task_processor.dart';
import 'package:linkvault/features/settings/repository/settings_csv_importer.dart';

void main() {
  late AppDatabase database;

  setUp(() => database = AppDatabase(NativeDatabase.memory()));
  tearDown(() => database.close());

  MetadataTaskProcessor processor(_Repository repository) {
    return MetadataTaskProcessor(
      database,
      repository,
      now: () => DateTime.now().add(const Duration(minutes: 1)),
    );
  }

  test('fills in picture and video but keeps imported text', () async {
    await SettingsCsvImporter(
      database,
    ).import('url,title,description\nhttps://example.com/a,Mine,My notes\n');

    await processor(_Repository()).processDueTasks();

    final link = await database.select(database.links).getSingle();
    final preview = await database.select(database.linkPreviews).getSingle();
    final task = await database.select(database.pendingTasks).getSingle();
    expect(link.title, 'Mine');
    expect(link.description, 'My notes');
    expect(link.sourceImageUrl, 'https://example.com/a.jpg');
    expect(link.metadataStatus, 'completed');
    expect(link.metadataFetchedAt, isNotNull);
    expect(preview.videoUrl, 'https://example.com/a.mp4');
    expect(task.status, 'completed');
  });

  test('works through every due task, not only the first batch', () async {
    final rows = List.generate(12, (i) => 'https://example.com/$i').join('\n');
    await SettingsCsvImporter(database).import('url\n$rows\n');
    final repository = _Repository();

    await processor(repository).processDueTasks(limit: 5);

    expect(repository.calls, 12);
    final tasks = await database.select(database.pendingTasks).get();
    expect(tasks.every((task) => task.status == 'completed'), isTrue);
  });

  test('stops after failures instead of retrying them at once', () async {
    await SettingsCsvImporter(database).import('url\nhttps://example.com/a\n');
    final repository = _Repository(fail: true);

    await processor(repository).processDueTasks();

    expect(repository.calls, 1);
    final task = await database.select(database.pendingTasks).getSingle();
    expect(task.status, 'failed');
  });
}

class _Repository implements AddLinkMetadataRepository {
  _Repository({this.fail = false});

  final bool fail;
  var calls = 0;

  @override
  Future<AddLinkMetadata> fetch(String rawUrl) async {
    calls++;
    if (fail) throw StateError('offline');
    return AddLinkMetadata(
      url: rawUrl,
      host: 'example.com',
      title: 'Page title',
      description: 'Page description',
      imageUrl: '$rawUrl.jpg',
      videoUrl: '$rawUrl.mp4',
      contentType: 'webpage',
    );
  }
}
