part of 'app_database.dart';

extension AppDatabasePreviewBackfill on AppDatabase {
  /// Links imported from CSV before imports fetched previews were marked
  /// complete without ever being fetched: no picture, no video. Queue a
  /// preview fetch for them that keeps their imported title and text.
  Future<void> backfillImportedPreviews() async {
    await customStatement(
      "INSERT OR IGNORE INTO pending_tasks (bookmark_id, task_type) "
      "SELECT l.id, 'fetchPreview' FROM links l "
      "WHERE l.metadata_fetched_at IS NULL "
      "AND l.metadata_status = 'completed' "
      "AND NOT EXISTS (SELECT 1 FROM link_previews p WHERE p.link_id = l.id)",
    );
  }
}
