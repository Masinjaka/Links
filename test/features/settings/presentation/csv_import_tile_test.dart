import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linkvault/core/database/app_database.dart';
import 'package:linkvault/core/database/providers/database_providers.dart';
import 'package:linkvault/features/settings/presentation/widgets/csv_import_tile.dart';
import 'package:linkvault/features/settings/provider/csv_import_providers.dart';
import '../../../support/fake_csv_file_picker.dart';

void main() {
  for (final (contents, message, count) in [
    (
      'url,title\nhttps://example.com,Imported',
      'Imported 1 link. Skipped 0 duplicates.',
      1,
    ),
    (
      'wrong\nInvalid',
      'Choose a valid Rohy CSV export (up to 20 MB). No links were imported.',
      0,
    ),
    (null, null, 0),
  ]) {
    testWidgets('CSV picker result: ${contents ?? 'cancelled'}', (
      tester,
    ) async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final picker = FakeCsvFilePicker(contents);
      var previewTriggers = 0;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(database),
            csvFilePickerProvider.overrideWithValue(picker),
            csvImportPreviewTriggerProvider.overrideWithValue(
              () => previewTriggers++,
            ),
          ],
          child: const MaterialApp(home: Scaffold(body: CsvImportTile())),
        ),
      );
      await tester.tap(find.byKey(const Key('settings-import-row')));
      await tester.pumpAndSettle();
      expect(picker.calls, 1);
      expect(await database.select(database.links).get(), hasLength(count));
      expect(previewTriggers, count);
      if (message != null) expect(find.text(message), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
