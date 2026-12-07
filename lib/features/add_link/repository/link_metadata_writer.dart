import 'package:drift/drift.dart';

import 'package:linkvault/core/database/app_database.dart';
import 'package:linkvault/features/add_link/repository/add_link_metadata_repository.dart';

class LinkMetadataWriter {
  const LinkMetadataWriter(this._db);

  /// Fetches the page and fills in everything about the link.
  static const fetchMetadata = 'fetchMetadata';

  /// Fetches the page for its picture, video and icon only, keeping the
  /// title and description the link already has (imported links).
  static const fetchPreview = 'fetchPreview';

  final AppDatabase _db;

  /// Stores [metadata] for link [id]; [keepText] leaves its title and
  /// description as they are.
  Future<void> write(
    int id,
    AddLinkMetadata? metadata, {
    bool keepText = false,
  }) async {
    if (metadata == null) return;
    final preview = LinkPreviewsCompanion.insert(
      linkId: id,
      previewTitle: metadata.title,
      previewDescription: Value(metadata.description),
      imageUrl: Value(metadata.imageUrl),
      videoUrl: Value(metadata.videoUrl),
    );
    // Upsert on link_id so a metadata refresh keeps the cached AI summary.
    await _db
        .into(_db.linkPreviews)
        .insert(
          preview,
          onConflict: DoUpdate(
            (_) => preview.copyWith(linkId: const Value.absent()),
            target: [_db.linkPreviews.linkId],
          ),
        );
    await (_db.update(_db.links)..where((table) => table.id.equals(id))).write(
      LinksCompanion(
        title: keepText ? const Value.absent() : Value(metadata.title),
        canonicalUrl: Value(metadata.canonicalUrl ?? metadata.url),
        domain: Value(metadata.host),
        description: keepText
            ? const Value.absent()
            : Value(metadata.description),
        sourceImageUrl: Value(metadata.imageUrl),
        faviconUrl: Value(metadata.siteIconUrl),
        readingTime: Value(metadata.readingTime ?? ''),
        contentType: Value(metadata.contentType),
        metadataStatus: const Value('completed'),
        metadataFetchedAt: Value(DateTime.now()),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> queue(int id, DateTime now, {String type = fetchMetadata}) {
    return _db
        .into(_db.pendingTasks)
        .insert(
          PendingTasksCompanion.insert(
            bookmarkId: id,
            taskType: type,
            nextRetryAt: Value(now),
          ),
          mode: InsertMode.insertOrIgnore,
        );
  }
}
