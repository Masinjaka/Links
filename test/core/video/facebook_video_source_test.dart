import 'package:flutter_test/flutter_test.dart';
import 'package:linkvault/core/video/video_source.dart';

void main() {
  test('recognises Facebook video links and reads their id', () {
    for (final (link, id) in const [
      (
        'https://www.facebook.com/watch/?v=1674307624427918',
        '1674307624427918',
      ),
      ('https://m.facebook.com/watch?v=1674307624427918', '1674307624427918'),
      ('https://web.facebook.com/reel/516921304760687/', '516921304760687'),
      (
        'https://web.facebook.com/cybernewscom/videos/a-six-legged-crab/1674307624427918/',
        '1674307624427918',
      ),
      (
        'https://facebook.com/somepage/videos/1117428294083637',
        '1117428294083637',
      ),
    ]) {
      final source = VideoSource.parse(link);
      expect(source?.kind, VideoSourceKind.facebook, reason: link);
      expect(source?.id, id, reason: link);
    }
  });

  test('share and fb.watch links are recognised without an id', () {
    for (final link in const [
      'https://www.facebook.com/share/v/1DjAqhLWVR/?mibextid=jmPrMh',
      'https://www.facebook.com/share/r/19dVKrY4T4/',
      'https://fb.watch/abc123/',
    ]) {
      final source = VideoSource.parse(link);
      expect(source?.kind, VideoSourceKind.facebook, reason: link);
      expect(source?.id, isEmpty, reason: link);
    }
  });

  test('ignores Facebook posts, profiles and share posts', () {
    for (final link in const [
      'https://www.facebook.com/share/p/1ECrFwPwuf/',
      'https://www.facebook.com/share/1E693sG9sq/',
      'https://web.facebook.com/optimada/posts/1742576781210328/',
      'https://web.facebook.com/people/Mavana-Handmade/61560089278579/',
      'https://www.facebook.com/somepage/videos/',
    ]) {
      expect(VideoSource.parse(link), isNull, reason: link);
    }
  });

  test('a share link plays the video it redirected to', () {
    final source = VideoSource.resolve(
      'https://www.facebook.com/share/r/1C5ijr1tYr/?mibextid=D5vuiz',
      canonical:
          'https://web.facebook.com/cybernewscom/videos/crab/1674307624427918/',
    );
    expect(source?.id, '1674307624427918');
    final player = source!.playerUri;
    expect(player.host, 'www.facebook.com');
    expect(player.path, '/plugins/video.php');
    expect(
      player.queryParameters['href'],
      'https://www.facebook.com/watch/?v=1674307624427918',
    );
    expect(player.queryParameters['show_text'], 'false');
  });

  test('a share link without a known target embeds the link itself', () {
    const link = 'https://www.facebook.com/share/v/1DjAqhLWVR/';
    final source = VideoSource.resolve(
      link,
      canonical: 'https://www.facebook.com/share/v/1DjAqhLWVR/',
    );
    expect(source?.playerUri.queryParameters['href'], link);
  });

  test('a share post plays only when it led to a video', () {
    const post = 'https://www.facebook.com/share/p/1J5L8FjWtU/';
    expect(
      VideoSource.resolve(
        post,
        canonical: 'https://web.facebook.com/optimada/posts/1742576781210328/',
      ),
      isNull,
    );
    expect(
      VideoSource.resolve(
        post,
        canonical: 'https://web.facebook.com/reel/516921304760687',
      )?.id,
      '516921304760687',
    );
  });

  test('Facebook links get no ready-made thumbnail', () {
    expect(
      VideoSource.parse(
        'https://web.facebook.com/reel/516921304760687',
      )?.thumbnailUrl,
      isNull,
    );
  });
}
