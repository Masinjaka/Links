import 'dart:convert';
import 'dart:typed_data';

/// Decodes an HTTP response body using the charset declared by the
/// `Content-Type` header or the document's `<meta charset>`, falling back to
/// UTF-8. Windows-1252 (what most "ISO-8859-1" pages really are) is mapped
/// explicitly because `dart:convert` has no codec for it.
class ResponseBodyDecoder {
  const ResponseBodyDecoder();

  static final _headerCharset = RegExp(
    r'charset\s*=\s*"?([\w.:-]+)',
    caseSensitive: false,
  );
  static final _metaCharset = RegExp(
    r'''<meta[^>]+charset\s*=\s*["']?\s*([\w.:-]+)''',
    caseSensitive: false,
  );

  String decode(Uint8List bytes, {String? contentType}) {
    final charset = charsetOf(bytes, contentType: contentType);
    switch (charset) {
      case 'iso-8859-1' ||
          'latin1' ||
          'latin-1' ||
          'windows-1252' ||
          'cp1252' ||
          'us-ascii' ||
          'ascii':
        return _windows1252(bytes);
      default:
        return utf8.decode(_withoutBom(bytes), allowMalformed: true);
    }
  }

  String? charsetOf(Uint8List bytes, {String? contentType}) {
    if (bytes.length >= 3 &&
        bytes[0] == 0xEF &&
        bytes[1] == 0xBB &&
        bytes[2] == 0xBF) {
      return 'utf-8';
    }
    final fromHeader = _headerCharset.firstMatch(contentType ?? '')?.group(1);
    if (fromHeader != null) return fromHeader.toLowerCase();
    final sniff = latin1.decode(
      bytes.length > 4096 ? bytes.sublist(0, 4096) : bytes,
    );
    return _metaCharset.firstMatch(sniff)?.group(1)?.toLowerCase();
  }

  Uint8List _withoutBom(Uint8List bytes) =>
      bytes.length >= 3 &&
          bytes[0] == 0xEF &&
          bytes[1] == 0xBB &&
          bytes[2] == 0xBF
      ? bytes.sublist(3)
      : bytes;

  static const _cp1252 = [
    0x20AC, 0x81, 0x201A, 0x0192, 0x201E, 0x2026, 0x2020, 0x2021, //
    0x02C6, 0x2030, 0x0160, 0x2039, 0x0152, 0x8D, 0x017D, 0x8F,
    0x90, 0x2018, 0x2019, 0x201C, 0x201D, 0x2022, 0x2013, 0x2014,
    0x02DC, 0x2122, 0x0161, 0x203A, 0x0153, 0x9D, 0x017E, 0x0178,
  ];

  String _windows1252(Uint8List bytes) => String.fromCharCodes([
    for (final byte in bytes)
      byte >= 0x80 && byte <= 0x9F ? _cp1252[byte - 0x80] : byte,
  ]);
}
