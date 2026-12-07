import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linkvault/features/add_link/provider/add_link_metadata_providers.dart';
import 'package:linkvault/core/database/providers/database_providers.dart';
import 'package:linkvault/features/settings/repository/settings_csv_importer.dart';
import 'package:linkvault/features/settings/service/csv_file_picker.dart';

final csvFilePickerProvider = Provider<CsvFilePicker>(
  (ref) => const SystemCsvFilePicker(),
);
final csvImporterProvider = Provider<SettingsCsvImporter>(
  (ref) => SettingsCsvImporter(ref.watch(appDatabaseProvider)),
);

/// Starts fetching pictures and videos for freshly imported links now,
/// rather than at the background runner's next tick.
final csvImportPreviewTriggerProvider = Provider<void Function()>(
  (ref) =>
      () => unawaited(ref.read(metadataTaskRunnerProvider).trigger()),
);
