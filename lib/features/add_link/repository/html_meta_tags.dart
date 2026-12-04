/// Parsed `<meta>` tags of a document, keyed by `property`, `name` and
/// `itemprop` (lower-cased). The first occurrence of a key wins.
class HtmlMetaTags {
  HtmlMetaTags._(this._values, this.head);

  factory HtmlMetaTags.parse(String html) {
    final head = _headOf(html);
    final values = <String, String>{};
    for (final tag in _metaTag.allMatches(head)) {
      final attributes = parseAttributes(tag.group(0)!);
      final content = attributes['content'];
      if (content == null || content.trim().isEmpty) continue;
      for (final key in const ['property', 'name', 'itemprop']) {
        final name = attributes[key]?.trim().toLowerCase();
        if (name == null || name.isEmpty) continue;
        values.putIfAbsent(name, () => content);
      }
    }
    return HtmlMetaTags._(values, head);
  }

  final Map<String, String> _values;

  /// The document head (or a bounded prefix) with scripts, styles and SVG
  /// removed, so markup inside them can never be mistaken for metadata.
  final String head;

  static final _metaTag = RegExp(r'<meta\b[^>]*>', caseSensitive: false);
  static final _attribute = RegExp(
    r'''([^\s=/>"']+)\s*=\s*(?:"([^"]*)"|'([^']*)'|([^\s>"']+))''',
  );
  static final _noise = RegExp(
    r'<(script|style|svg|noscript|template)\b[\s\S]*?</\1\s*>',
    caseSensitive: false,
  );
  static const _maxScan = 512 * 1024;

  /// First non-empty value among [keys] (case-insensitive).
  String? first(List<String> keys) {
    for (final key in keys) {
      final value = _values[key.toLowerCase()];
      if (value != null) return value;
    }
    return null;
  }

  static Map<String, String> parseAttributes(String tag) => {
    for (final match in _attribute.allMatches(tag))
      match.group(1)!.toLowerCase():
          match.group(2) ?? match.group(3) ?? match.group(4) ?? '',
  };

  static String _headOf(String html) {
    final bounded = html.length > _maxScan ? html.substring(0, _maxScan) : html;
    final end = bounded.toLowerCase().indexOf('</head>');
    final head = end < 0 ? bounded : bounded.substring(0, end);
    return head.replaceAll(_noise, ' ');
  }
}
