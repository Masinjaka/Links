import 'package:csv/csv.dart';
import 'package:linkvault/features/add_link/domain/normalized_url.dart';
import 'package:linkvault/features/settings/domain/csv_bookmark.dart';

class SettingsCsvParser {
  const SettingsCsvParser();

  List<CsvBookmark> parse(String input) {
    final text = input.replaceFirst(RegExp(r'^\uFEFF'), '');
    final firstLineEnd = text.indexOf('\n');
    final windowsLines = firstLineEnd > 0 && text[firstLineEnd - 1] == '\r';
    final rows = CsvToListConverter(
      shouldParseNumbers: false,
      allowInvalid: false,
      eol: windowsLines ? '\r\n' : '\n',
    ).convert(text);
    if (rows.isEmpty) throw const FormatException('CSV is empty.');
    final headers = rows.first
        .map((v) => v.toString().trim().toLowerCase())
        .toList();
    if (!headers.contains('url') || headers.toSet().length != headers.length) {
      throw const FormatException('CSV needs a unique url column.');
    }
    final bookmarks = <CsvBookmark>[];
    for (var index = 1; index < rows.length; index++) {
      final row = rows[index].map((v) => v.toString()).toList();
      if (row.every((v) => v.trim().isEmpty)) continue;
      if (row.length != headers.length) {
        throw FormatException('Invalid columns in CSV row ${index + 1}.');
      }
      String cell(String name) {
        final position = headers.indexOf(name);
        return position < 0 ? '' : row[position];
      }

      final archived = cell('is_archived').trim().toLowerCase();
      if (!{'', 'true', 'false'}.contains(archived)) {
        throw FormatException('Invalid archive flag in CSV row ${index + 1}.');
      }
      bookmarks.add(
        CsvBookmark(
          url: const UrlNormalizer().normalize(cell('url')),
          title: cell('title'),
          description: cell('description'),
          tags: cell('tags')
              .split('|')
              .map((v) => v.trim().toUpperCase())
              .where((v) => v.isNotEmpty)
              .toSet()
              .toList(),
          archived: archived == 'true',
        ),
      );
    }
    return bookmarks;
  }
}
