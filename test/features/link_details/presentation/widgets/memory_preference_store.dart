import 'package:linkvault/features/settings/repository/app_preference_store.dart';

/// Preferences kept in memory, optionally starting from [values].
class MemoryPreferenceStore implements AppPreferenceStore {
  MemoryPreferenceStore([Map<String, String>? values]) : values = {...?values};

  final Map<String, String> values;

  @override
  Future<String?> readString(String key) async => values[key];

  @override
  Future<void> writeString(String key, String value) async {
    values[key] = value;
  }
}
