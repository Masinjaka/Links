import 'package:linkvault/core/text/html_text_cleaner.dart';

const _cleaner = HtmlTextCleaner();

/// Display-safe versions of text saved from web pages. Older rows may still
/// hold raw HTML entities (`&#xe9;`), so text is cleaned when shown too.
extension StoredText on String {
  String get cleanLine => _cleaner.line(this) ?? '';
  String get cleanParagraph => _cleaner.paragraph(this) ?? '';
}
