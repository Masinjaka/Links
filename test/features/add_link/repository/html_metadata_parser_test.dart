import 'package:flutter_test/flutter_test.dart';
import 'package:linkvault/features/add_link/repository/add_link_metadata.dart';
import 'package:linkvault/features/add_link/repository/html_metadata_parser.dart';

void main() {
  const parser = HtmlMetadataParser();
  final base = Uri.parse('https://example.com/post');

  AddLinkMetadata parse(String html, {String? type = 'text/html'}) =>
      parser.parse(
        url: base.toString(),
        responseUrl: base,
        body: html,
        contentTypeHeader: type,
      );

  test('decodes hex, decimal and named entities in descriptions', () {
    final meta = parse(
      '<head><meta property="og:description" content="Cr&#xe9;ez un compte '
      '&#x2019;ami &#8217;s &eacute;t&eacute; &amp;#39;quoted&amp;#39; &hellip;"></head>',
    );
    expect(meta.description, "Créez un compte ’ami ’s été 'quoted' …");
  });

  test('keeps apostrophes inside double-quoted attributes', () {
    final meta = parse(
      '<meta name="description" content="It\'s a "quoted" thing">'.replaceAll(
        '"quoted"',
        '&quot;quoted&quot;',
      ),
    );
    expect(meta.description, 'It\'s a "quoted" thing');
  });

  test('reads twitter tags written with name= and attributes in any order', () {
    final meta = parse(
      '<meta content="Tweet text" name="twitter:description">'
      '<meta name=twitter:title content="Bird">'
      '<meta name="twitter:image" content="/img.png">',
    );
    expect(meta.title, 'Bird');
    expect(meta.description, 'Tweet text');
    expect(meta.imageUrl, 'https://example.com/img.png');
  });

  test('ignores metadata-looking markup inside scripts and the body', () {
    final meta = parse(
      '<head><script>var x = \'<meta name="description" content="nope">\';</script>'
      '<title>Real <b>title</b></title></head>'
      '<body><meta name="description" content="body noise"></body>',
    );
    expect(meta.title, 'Real title');
    expect(meta.description, '');
  });

  test('drops JSON or code noise but keeps paragraph breaks', () {
    expect(
      parse('<meta name="description" content=\'{"a":1}\'>').description,
      '',
    );
    final meta = parse(
      '<meta property="og:description" content="Line one\n\n\n  Line two">',
    );
    expect(meta.description, 'Line one\n\nLine two');
  });

  test('detects videos from og:video and og:type', () {
    final meta = parse(
      '<meta property="og:type" content="video.other">'
      '<meta property="og:video:secure_url" content="https://cdn.example.com/v.mp4">',
    );
    expect(meta.contentType, 'video');
    expect(meta.videoUrl, 'https://cdn.example.com/v.mp4');
  });

  test('does not parse binary responses as HTML', () {
    final meta = parse('%PDF-1.7 <title>x</title>', type: 'application/pdf');
    expect(meta.contentType, 'pdf');
    expect(meta.title, 'post');
    expect(meta.description, '');
  });
}
