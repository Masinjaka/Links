import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/core/database/app_database.dart';

void main() {
  late AppDatabase database;

  setUp(() => database = AppDatabase(NativeDatabase.memory()));
  tearDown(() => database.close());

  Future<int> link(String url, {DateTime? fetchedAt, String? status}) {
    return database
        .into(database.links)
        .insert(
          LinksCompanion.insert(
            title: url,
            url: url,
            domain: 'example.com',
            metadataStatus: Value(status ?? 'completed'),
            metadataFetchedAt: Value(fetchedAt),
          ),
        );
  }

  test(
    'queues a preview fetch only for never-fetched imported links',
    () async {
      final imported = await link('https://example.com/imported');
      await link('https://example.com/fetched', fetchedAt: DateTime(2026));
      await link('https://example.com/pending', status: 'pending');
      final withPreview = await link('https://example.com/preview');
      await database
          .into(database.linkPreviews)
          .insert(
            LinkPreviewsCompanion.insert(
              linkId: withPreview,
              previewTitle: 'Preview',
            ),
          );

      await database.backfillImportedPreviews();
      await database.backfillImportedPreviews();

      final tasks = await database.select(database.pendingTasks).get();
      expect(tasks, hasLength(1));
      expect(tasks.single.bookmarkId, imported);
      expect(tasks.single.taskType, 'fetchPreview');
      expect(tasks.single.status, 'pending');
      expect(
        tasks.single.nextRetryAt.isBefore(
          DateTime.now().add(const Duration(seconds: 1)),
        ),
        isTrue,
      );
    },
  );
}
