import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:linkvault/features/add_link/repository/response_body_decoder.dart';

void main() {
  const decoder = ResponseBodyDecoder();

  test('decodes windows-1252 declared in the Content-Type header', () {
    final bytes = Uint8List.fromList([
      0x43,
      0x72,
      0xE9,
      0x65,
      0x7A,
      0x20,
      0x92,
      0x93,
      0x94,
    ]);
    expect(
      decoder.decode(bytes, contentType: 'text/html; charset=ISO-8859-1'),
      'Créez ’“”',
    );
  });

  test('falls back to the meta charset when the header has none', () {
    final html = latin1.encode('<meta charset="windows-1252"><p>café</p>');
    expect(
      decoder.decode(Uint8List.fromList(html), contentType: 'text/html'),
      contains('café'),
    );
  });

  test('defaults to UTF-8 and strips the byte order mark', () {
    final bytes = Uint8List.fromList([
      0xEF,
      0xBB,
      0xBF,
      ...utf8.encode('été 🌼'),
    ]);
    expect(decoder.decode(bytes), 'été 🌼');
  });
}
