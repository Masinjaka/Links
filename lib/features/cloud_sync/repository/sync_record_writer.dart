import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:linkvault/core/database/app_database.dart';
import 'package:linkvault/features/add_link/repository/link_relationship_writer.dart';
import 'package:linkvault/features/settings/repository/app_preference_store.dart';

class SyncRecordWriter {
  SyncRecordWriter(this.db);
  final AppDatabase db;

  Future<void> write(String key, String payload) async {
    final split = key.indexOf(':');
    final kind = key.substring(0, split);
    final identity = key.substring(split + 1);
    final decoded = jsonDecode(payload);
    if (kind == 'preference') {
      if (!{'theme', 'accent', 'language'}.contains(identity)) return;
      if (decoded is String) {
        await DriftAppPreferenceStore(db).writeString(identity, decoded);
      }
      return;
    }
    if (kind == 'collection') {
      final existing = await (db.select(
        db.collections,
      )..where((t) => t.title.equals(identity))).getSingleOrNull();
      if (decoded == null) {
        if (existing != null) {
          await (db.delete(
            db.collectionLinks,
          )..where((t) => t.collectionId.equals(existing.id))).go();
          await (db.delete(
            db.collections,
          )..where((t) => t.id.equals(existing.id))).go();
        }
      } else {
        final data = Map<String, dynamic>.from(decoded as Map);
        final row = Collection.fromJson({...data, 'id': existing?.id ?? 0});
        await db
            .into(db.collections)
            .insertOnConflictUpdate(
              row
                  .toCompanion(true)
                  .copyWith(
                    id: existing == null
                        ? const Value.absent()
                        : Value(existing.id),
                  ),
            );
      }
      return;
    }
    if (kind != 'link') return;
    final existing = await (db.select(
      db.links,
    )..where((t) => t.url.equals(identity))).getSingleOrNull();
    if (decoded == null) {
      if (existing == null) return;
      final id = existing.id;
      await (db.delete(db.linkTags)..where((t) => t.linkId.equals(id))).go();
      await (db.delete(
        db.collectionLinks,
      )..where((t) => t.linkId.equals(id))).go();
      await (db.delete(
        db.pendingTasks,
      )..where((t) => t.bookmarkId.equals(id))).go();
      await (db.delete(
        db.bookmarkSnapshots,
      )..where((t) => t.bookmarkId.equals(id))).go();
      await (db.delete(
        db.linkPreviews,
      )..where((t) => t.linkId.equals(id))).go();
      await (db.delete(db.links)..where((t) => t.id.equals(id))).go();
      await db.customStatement(
        'DELETE FROM link_search WHERE bookmark_id = ?',
        [id],
      );
      return;
    }
    final data = Map<String, dynamic>.from(decoded as Map);
    final row = Link.fromJson({
      ...data, 'id': existing?.id ?? 0,
      // Files and background tasks are device-specific.
      'offlineStatus': existing?.offlineStatus ?? 'unavailable',
    });
    await db
        .into(db.links)
        .insertOnConflictUpdate(
          row
              .toCompanion(true)
              .copyWith(
                id: existing == null
                    ? const Value.absent()
                    : Value(existing.id),
              ),
        );
    final link = await (db.select(
      db.links,
    )..where((t) => t.url.equals(identity))).getSingle();
    await (db.delete(db.linkTags)..where((t) => t.linkId.equals(link.id))).go();
    await (db.delete(
      db.collectionLinks,
    )..where((t) => t.linkId.equals(link.id))).go();
    final relationships = LinkRelationshipWriter(db);
    for (final name in (data['tags'] as List).cast<String>()) {
      final tagId = await relationships.ensureTag(name);
      await db
          .into(db.linkTags)
          .insert(LinkTagsCompanion.insert(linkId: link.id, tagId: tagId));
    }
    for (final title in (data['collections'] as List).cast<String>()) {
      final collection = await (db.select(
        db.collections,
      )..where((t) => t.title.equals(title))).getSingleOrNull();
      if (collection != null) {
        await db
            .into(db.collectionLinks)
            .insert(
              CollectionLinksCompanion.insert(
                collectionId: collection.id,
                linkId: link.id,
              ),
            );
      }
    }
    await db.refreshSearchEntry(link.id);
  }
}
