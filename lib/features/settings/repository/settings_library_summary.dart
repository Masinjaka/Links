import 'package:linkvault/core/database/app_database.dart';
import 'package:linkvault/features/settings/domain/library_summary.dart';

/// The library's counts in one small query, refreshed when any of the
/// counted tables change.
mixin SettingsLibrarySummary {
  AppDatabase get settingsDatabase;

  Stream<LibrarySummary> watchLibrarySummary() {
    final database = settingsDatabase;
    return database
        .customSelect(
          '''
          SELECT
            (SELECT COUNT(*) FROM links
              WHERE status IN ('active', 'inbox')) AS links,
            (SELECT COUNT(*) FROM collections
              WHERE is_archived = 0) AS collections,
            (SELECT COUNT(*) FROM (
              SELECT UPPER(TRIM(name)) AS tag FROM tags
              UNION
              SELECT UPPER(TRIM(tag_name)) FROM collections
                WHERE TRIM(tag_name) <> ''
            ) WHERE tag NOT IN ('ARCHIVE', 'ARCHIVED')) AS tags,
            (SELECT COUNT(*) FROM links WHERE status = 'archived')
              + (SELECT COUNT(*) FROM collections
                WHERE is_archived = 1) AS archived
          ''',
          readsFrom: {database.links, database.collections, database.tags},
        )
        .watchSingle()
        .map(
          (row) => LibrarySummary(
            links: row.read<int>('links'),
            collections: row.read<int>('collections'),
            tags: row.read<int>('tags'),
            archived: row.read<int>('archived'),
          ),
        );
  }
}
