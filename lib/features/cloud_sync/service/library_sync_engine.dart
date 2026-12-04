import 'package:linkvault/features/cloud_sync/repository/cloud_record_store.dart';
import 'package:linkvault/features/cloud_sync/repository/local_sync_store.dart';

class LibrarySyncEngine {
  LibrarySyncEngine(this._local, this._remote);
  final LocalSyncStore _local;
  final CloudRecordStore _remote;
  static const tombstone = 'null';

  Future<bool> sync(String ownerId) async {
    final before = await _local.snapshot();
    final baseline = await _local.baseline();
    final remote = await _remote.readAll(ownerId);
    final merged = Map<String, String>.of(remote);
    // Unsynced local changes win a conflict. Absent remote rows are not deletes;
    // deletions are permanent tombstones so long-offline devices can catch up.
    for (final key in {...before.keys, ...baseline.keys}) {
      final value = before[key] ?? tombstone;
      if (value != (baseline[key] ?? tombstone)) {
        if (remote[key] != value) await _remote.write(ownerId, key, value);
        merged[key] = value;
      }
    }
    // A transaction rechecks the snapshot, preserving edits made during I/O.
    await _local.apply(merged, before);
    await _local.saveBaseline(merged);
    return merged.entries.any(
      (e) => e.key.startsWith('preference:') && e.value != before[e.key],
    );
  }
}
