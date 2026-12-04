abstract interface class CloudRecordStore {
  Future<Map<String, String>> readAll(String ownerId);
  Future<void> write(String ownerId, String key, String payload);
}
