/// Turns raw HTML attribute/element text into clean, human-readable text.
///
/// Handles numeric (`&#233;`, `&#xe9;`) and common named entities, entities
/// that were encoded twice (`&amp;#39;`), stray tags, control and zero-width
/// characters, and whitespace runs.
class HtmlTextCleaner {
  const HtmlTextCleaner();

  static final _entity = RegExp(
    r'&(#[xX][0-9a-fA-F]+|#\d+|[a-zA-Z][a-zA-Z0-9]*);',
  );
  static final _tags = RegExp(r'<[^>]*>');
  static final _invisible = RegExp(
    '[\u0000-\u0008\u000B\u000C\u000E-\u001F\u007F​-‍⁠﻿]',
  );
  static final _spaces = RegExp(r'[ \t\r\f ]+');
  static final _blankLines = RegExp(r'\s*\n\s*\n\s*');
  static final _newline = RegExp(r' ?\n ?');

  static const _named = {
    'amp': '&',
    'lt': '<',
    'gt': '>',
    'quot': '"',
    'apos': "'",
    'nbsp': ' ',
    'ensp': ' ',
    'emsp': ' ',
    'thinsp': ' ',
    'ndash': '–',
    'mdash': '—',
    'hellip': '…',
    'bull': '•',
    'middot': '·',
    'lsquo': '‘',
    'rsquo': '’',
    'sbquo': '‚',
    'ldquo': '“',
    'rdquo': '”',
    'bdquo': '„',
    'laquo': '«',
    'raquo': '»',
    'lsaquo': '‹',
    'rsaquo': '›',
    'copy': '©',
    'reg': '®',
    'trade': '™',
    'deg': '°',
    'euro': '€',
    'pound': '£',
    'yen': '¥',
    'cent': '¢',
    'sect': '§',
    'para': '¶',
    'times': '×',
    'divide': '÷',
    'plusmn': '±',
    'frac12': '½',
    'agrave': 'à',
    'aacute': 'á',
    'acirc': 'â',
    'atilde': 'ã',
    'auml': 'ä',
    'aring': 'å',
    'aelig': 'æ',
    'ccedil': 'ç',
    'egrave': 'è',
    'eacute': 'é',
    'ecirc': 'ê',
    'euml': 'ë',
    'igrave': 'ì',
    'iacute': 'í',
    'icirc': 'î',
    'iuml': 'ï',
    'ntilde': 'ñ',
    'ograve': 'ò',
    'oacute': 'ó',
    'ocirc': 'ô',
    'otilde': 'õ',
    'ouml': 'ö',
    'oslash': 'ø',
    'oelig': 'œ',
    'ugrave': 'ù',
    'uacute': 'ú',
    'ucirc': 'û',
    'uuml': 'ü',
    'yacute': 'ý',
    'yuml': 'ÿ',
    'szlig': 'ß',
    'Agrave': 'À',
    'Aacute': 'Á',
    'Acirc': 'Â',
    'Auml': 'Ä',
    'Ccedil': 'Ç',
    'Egrave': 'È',
    'Eacute': 'É',
    'Ecirc': 'Ê',
    'Euml': 'Ë',
    'Icirc': 'Î',
    'Iuml': 'Ï',
    'Ocirc': 'Ô',
    'Ouml': 'Ö',
    'OElig': 'Œ',
    'Ugrave': 'Ù',
    'Ucirc': 'Û',
    'Uuml': 'Ü',
    'Ntilde': 'Ñ',
  };

  /// Decodes entities (twice, for double-encoded text) without other cleanup.
  String decodeEntities(String value) => _decodeOnce(_decodeOnce(value));

  /// Single-line text: titles, labels, attribute values.
  String? line(String? value) {
    final text = _normalise(value)?.replaceAll(RegExp(r'\s+'), ' ').trim();
    return text == null || text.isEmpty ? null : text;
  }

  /// Multi-line text such as descriptions; keeps paragraph breaks.
  String? paragraph(String? value) {
    final text = _normalise(value)
        ?.replaceAll(_spaces, ' ')
        .replaceAll(_blankLines, '\n\n')
        .replaceAll(_newline, '\n')
        .trim();
    return text == null || text.isEmpty ? null : text;
  }

  String? _normalise(String? value) {
    if (value == null) return null;
    final decoded = decodeEntities(value.replaceAll(_tags, ' '));
    return decoded.replaceAll(_tags, ' ').replaceAll(_invisible, '');
  }

  String _decodeOnce(String value) {
    if (!value.contains('&')) return value;
    return value.replaceAllMapped(_entity, (match) {
      final body = match.group(1)!;
      if (body.startsWith('#')) {
        final hex = body.length > 1 && (body[1] == 'x' || body[1] == 'X');
        final code = int.tryParse(
          hex ? body.substring(2) : body.substring(1),
          radix: hex ? 16 : 10,
        );
        if (code == null || code <= 0 || code > 0x10FFFF) return match[0]!;
        return String.fromCharCode(code);
      }
      return _named[body] ?? _named[body.toLowerCase()] ?? match[0]!;
    });
  }
}
