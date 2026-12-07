import 'package:drift/drift.dart';
import 'package:linkvault/core/database/app_database.dart';
import 'package:linkvault/features/add_link/repository/link_metadata_writer.dart';
import 'settings_csv_parser.dart';

class SettingsCsvImporter {
  const SettingsCsvImporter(this.database);
  final AppDatabase database;

  Future<({int imported, int skipped})> import(String csv) async {
    // Validate the complete document before changing the library.
    final bookmarks = const SettingsCsvParser().parse(csv);
    final previews = LinkMetadataWriter(database);
    return database.transaction(() async {
      final known = <String>{};
      for (final link in await database.select(database.links).get()) {
        known.add(link.normalizedUrl.isEmpty ? link.url : link.normalizedUrl);
        known.add(link.url);
      }
      final tags = {
        for (final tag in await database.select(database.tags).get())
          tag.name: tag.id,
      };
      var imported = 0;
      var skipped = 0;
      final now = DateTime.now();
      for (final bookmark in bookmarks) {
        final identity = bookmark.url;
        if (known.contains(identity.original) ||
            known.contains(identity.normalized)) {
          skipped++;
          continue;
        }
        final id = await database
            .into(database.links)
            .insert(
              LinksCompanion.insert(
                title: bookmark.title.isEmpty
                    ? identity.domain
                    : bookmark.title,
                url: identity.original,
                originalUrl: Value(identity.original),
                normalizedUrl: Value(identity.normalized),
                urlHash: Value(identity.hash),
                domain: identity.domain,
                description: Value(bookmark.description),
                status: Value(
                  bookmark.archived
                      ? 'archived'
                      : bookmark.tags.isEmpty
                      ? 'inbox'
                      : 'active',
                ),
                isArchived: Value(bookmark.archived),
                archivedAt: Value(bookmark.archived ? now : null),
                // Pictures and videos are fetched in the background; the
                // exported title and description are kept (fetchPreview).
                metadataStatus: const Value('pending'),
                createdAt: Value(now),
                updatedAt: Value(now),
              ),
            );
        for (final name in bookmark.tags) {
          final tag = tags[name] ??= await database
              .into(database.tags)
              .insert(TagsCompanion.insert(name: name));
          await database
              .into(database.linkTags)
              .insert(LinkTagsCompanion.insert(linkId: id, tagId: tag));
        }
        await previews.queue(id, now, type: LinkMetadataWriter.fetchPreview);
        await database.refreshSearchEntry(id);
        known.add(identity.original);
        known.add(identity.normalized);
        imported++;
      }
      return (imported: imported, skipped: skipped);
    });
  }
}
