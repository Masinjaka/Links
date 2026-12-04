import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linkvault/core/database/providers/database_providers.dart';
import 'package:linkvault/features/settings/repository/settings_csv_importer.dart';
import 'package:linkvault/features/settings/service/csv_file_picker.dart';

final csvFilePickerProvider = Provider<CsvFilePicker>(
  (ref) => const SystemCsvFilePicker(),
);
final csvImporterProvider = Provider<SettingsCsvImporter>(
  (ref) => SettingsCsvImporter(ref.watch(appDatabaseProvider)),
);
