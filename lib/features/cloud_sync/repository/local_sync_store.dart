abstract interface class LocalSyncStore {
  Future<Map<String, String>> snapshot();
  Future<Map<String, String>> baseline();
  Future<void> saveBaseline(Map<String, String> records);
  Future<void> apply(Map<String, String> records, Map<String, String> expected);
}
