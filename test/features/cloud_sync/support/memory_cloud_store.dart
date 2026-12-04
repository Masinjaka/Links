import 'package:linkvault/features/cloud_sync/repository/cloud_record_store.dart';

class MemoryCloudStore implements CloudRecordStore {
  final records = <String, String>{};
  int writes = 0;
  bool fail = false;
  int? failAfterWrites;
  Future<void> Function()? onRead;

  @override
  Future<Map<String, String>> readAll(String ownerId) async {
    if (fail) throw Exception('Offline');
    await onRead?.call();
    return Map.of(records);
  }

  @override
  Future<void> write(String ownerId, String key, String payload) async {
    if (fail) throw Exception('Offline');
    if (failAfterWrites != null && writes >= failAfterWrites!) {
      throw Exception('Connection interrupted');
    }
    writes++;
    records[key] = payload;
  }
}
