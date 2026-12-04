import 'package:linkvault/features/add_link/repository/add_link_metadata.dart';
import 'package:linkvault/features/add_link/repository/html_meta_tags.dart';
import 'package:linkvault/core/text/html_text_cleaner.dart';
import 'package:linkvault/core/video/video_source.dart';

class HtmlMetadataParser {
  const HtmlMetadataParser();

  static const _text = HtmlTextCleaner();
  static const _maxDescription = 600;
  static final _title = RegExp(
    r'<title[^>]*>([\s\S]*?)</title>',
    caseSensitive: false,
  );
  static final _linkTag = RegExp(r'<link\b[^>]*>', caseSensitive: false);

  String displayHost(Uri uri) {
    final host = uri.host.trim();
    return host.isEmpty ? 'local' : host;
  }

  AddLinkMetadata parse({
    required String url,
    required Uri responseUrl,
    required String body,
    String? contentTypeHeader,
  }) {
    final host = displayHost(Uri.parse(url));
    final file = VideoSource.parse(url)?.kind == VideoSourceKind.file;
    final type = file ? 'video' : contentType(contentTypeHeader);
    if (type != 'webpage') return _file(url, host, responseUrl, type);
    final meta = HtmlMetaTags.parse(body);
    final video = resolveUrl(
      responseUrl,
      meta.first(const [
        'og:video:secure_url',
        'og:video:url',
        'og:video',
        'twitter:player:stream',
      ]),
    );
    final ogType = meta.first(const ['og:type'])?.toLowerCase() ?? '';
    return AddLinkMetadata(
      url: url,
      host: host,
      title:
          _text.line(meta.first(const ['og:title', 'twitter:title'])) ??
          _text.line(_title.firstMatch(meta.head)?.group(1)) ??
          host,
      description: description(meta) ?? '',
      imageUrl: resolveUrl(
        responseUrl,
        meta.first(const [
          'og:image:secure_url',
          'og:image',
          'og:image:url',
          'twitter:image',
          'twitter:image:src',
          'image',
        ]),
      ),
      siteIconUrl:
          resolveUrl(responseUrl, _linkHref(meta.head, 'icon')) ??
          faviconUrl(responseUrl),
      readingTime: estimateReadingTime(body),
      canonicalUrl:
          resolveUrl(responseUrl, _linkHref(meta.head, 'canonical')) ??
          responseUrl.toString(),
      contentType: video != null || ogType.startsWith('video') ? 'video' : type,
      videoUrl: video,
    );
  }

  /// Best human-readable description, or null when the page only offers
  /// markup, code or JSON-looking noise.
  String? description(HtmlMetaTags meta) {
    final text = _text.paragraph(
      meta.first(const [
        'og:description',
        'twitter:description',
        'description',
      ]),
    );
    if (text == null || !_looksLikeProse(text)) return null;
    return text.length <= _maxDescription
        ? text
        : '${text.substring(0, _maxDescription).trimRight()}…';
  }

  String? resolveUrl(Uri baseUrl, String? value) {
    final cleaned = _text.line(value);
    if (cleaned == null) return null;
    final parsed = Uri.tryParse(cleaned);
    if (parsed == null) return null;
    final resolved = parsed.hasScheme ? parsed : baseUrl.resolveUri(parsed);
    return resolved.isScheme('http') || resolved.isScheme('https')
        ? resolved.toString()
        : null;
  }

  String? faviconUrl(Uri uri) {
    if (!uri.hasScheme || uri.host.isEmpty) return null;
    return Uri.https('www.google.com', '/s2/favicons', {
      'domain': uri.host,
      'sz': '128',
    }).toString();
  }

  String contentType(String? header) {
    final value = header?.toLowerCase() ?? '';
    if (value.contains('application/pdf')) return 'pdf';
    if (value.contains('image/')) return 'image';
    if (value.contains('video/')) return 'video';
    if (value.contains('audio/')) return 'audio';
    return 'webpage';
  }

  String? estimateReadingTime(String html) {
    final text = html
        .replaceAll(
          RegExp(r'<(script|style)[\s\S]*?</\1>', caseSensitive: false),
          ' ',
        )
        .replaceAll(RegExp(r'<[^>]+>'), ' ')
        .replaceAll(RegExp(r'&[a-zA-Z#0-9]+;'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (text.isEmpty) return null;
    final words = text.split(' ').where((word) => word.isNotEmpty).length;
    if (words < 80) return null;
    return 'READ_${(words / 200).ceil().clamp(1, 99)}_MIN';
  }

  AddLinkMetadata _file(String url, String host, Uri responseUrl, String type) {
    final segments = responseUrl.pathSegments.where((s) => s.isNotEmpty);
    final name = segments.isEmpty
        ? null
        : _text.line(Uri.decodeComponent(segments.last));
    return AddLinkMetadata(
      url: url,
      host: host,
      title: name ?? host,
      description: '',
      imageUrl: type == 'image' ? responseUrl.toString() : null,
      siteIconUrl: faviconUrl(responseUrl),
      canonicalUrl: responseUrl.toString(),
      contentType: type,
      videoUrl: type == 'video' ? responseUrl.toString() : null,
    );
  }

  String? _linkHref(String head, String rel) {
    for (final match in _linkTag.allMatches(head)) {
      final attributes = HtmlMetaTags.parseAttributes(match.group(0)!);
      final rels = (attributes['rel'] ?? '').toLowerCase().split(
        RegExp(r'\s+'),
      );
      if (rels.any(
        (value) => value == rel || (rel == 'icon' && value.endsWith('icon')),
      )) {
        return attributes['href'];
      }
    }
    return null;
  }

  static final _code = RegExp(r'function\s*\(|=>|\{\s*"|^\s*[\[{]');

  bool _looksLikeProse(String text) {
    if (_code.hasMatch(text)) return false;
    final letters = RegExp(r'\p{L}', unicode: true).allMatches(text).length;
    return letters >= 3 && letters / text.length >= .35;
  }
}
