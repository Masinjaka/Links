import 'package:file_selector/file_selector.dart';

abstract interface class CsvFilePicker {
  Future<String?> pick();
}

class SystemCsvFilePicker implements CsvFilePicker {
  const SystemCsvFilePicker();

  @override
  Future<String?> pick() async {
    final file = await openFile(
      acceptedTypeGroups: [
        const XTypeGroup(
          label: 'CSV',
          extensions: ['csv'],
          mimeTypes: ['text/csv', 'text/plain'],
          uniformTypeIdentifiers: [
            'public.comma-separated-values-text',
            'public.text',
          ],
        ),
      ],
    );
    if (file == null) return null;
    if (await file.length() > 20 * 1024 * 1024) {
      throw const FormatException('CSV files must be 20 MB or smaller.');
    }
    return file.readAsString();
  }
}
