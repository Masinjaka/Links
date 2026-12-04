import 'package:linkvault/features/settings/service/csv_file_picker.dart';

class FakeCsvFilePicker implements CsvFilePicker {
  FakeCsvFilePicker(this.contents);
  final String? contents;
  int calls = 0;

  @override
  Future<String?> pick() async {
    calls++;
    return contents;
  }
}
