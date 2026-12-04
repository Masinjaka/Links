class AppwriteConfiguration {
  const AppwriteConfiguration();

  String get endpoint => const String.fromEnvironment('APPWRITE_URL');
  String get projectId => const String.fromEnvironment('APPWRITE_PROJECT_ID');
  String get databaseId => const String.fromEnvironment('APPWRITE_DB_ID');
  String get tableId => const String.fromEnvironment(
    'APPWRITE_SYNC_TABLE_ID',
    defaultValue: 'sync_records',
  );
  bool get isConfigured =>
      Uri.tryParse(endpoint)?.scheme == 'https' &&
      projectId.isNotEmpty &&
      databaseId.isNotEmpty;
}
