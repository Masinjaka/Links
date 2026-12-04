import 'package:drift/drift.dart';

import 'package:linkvault/core/database/app_database.dart';

/// Keeps a link's TL;DR next to its preview so it is generated once and
/// read offline afterwards.
class AiSummaryStore {
  const AiSummaryStore(this._db);

  final AppDatabase _db;

  Future<void> save({
    required int linkId,
    required String title,
    required String summary,
  }) {
    final now = DateTime.now();
    return _db
        .into(_db.linkPreviews)
        .insert(
          LinkPreviewsCompanion.insert(
            linkId: linkId,
            previewTitle: title,
            aiSummary: Value(summary),
            aiSummaryAt: Value(now),
          ),
          onConflict: DoUpdate(
            (_) => LinkPreviewsCompanion(
              aiSummary: Value(summary),
              aiSummaryAt: Value(now),
            ),
            target: [_db.linkPreviews.linkId],
          ),
        );
  }
}
