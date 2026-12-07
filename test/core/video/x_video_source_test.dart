import 'package:flutter_test/flutter_test.dart';
import 'package:linkvault/core/video/video_source.dart';

void main() {
  const frame =
      'https://pbs.twimg.com/amplify_video_thumb/2105700251235676163/img/a.jpg';

  test('X posts are recognised in the shapes people share them', () {
    for (final link in const [
      'https://x.com/rybinfx/status/2105700296760688790',
      'https://x.com/someone/status/2105700296760688790/video/1?s=09',
      'https://twitter.com/someone/status/2105700296760688790',
      'https://mobile.twitter.com/i/web/status/2105700296760688790',
      'https://www.x.com/i/status/2105700296760688790',
    ]) {
      final source = VideoSource.parse(link);
      expect(source?.kind, VideoSourceKind.x, reason: link);
      expect(source?.id, '2105700296760688790', reason: link);
    }
  });

  test('other X pages are not posts', () {
    for (final link in const [
      'https://x.com/rybinfx',
      'https://x.com/rybinfx/status/',
      'https://x.com/home',
    ]) {
      expect(VideoSource.parse(link), isNull, reason: link);
    }
  });

  test('a post plays only when its picture is a video frame', () {
    const link = 'https://x.com/rybinfx/status/2105700296760688790';
    expect(VideoSource.resolve(link, picture: frame)?.kind, VideoSourceKind.x);
    expect(
      VideoSource.resolve(
        link,
        picture: 'https://pbs.twimg.com/media/GxYz.jpg',
      ),
      isNull,
    );
    expect(VideoSource.resolve(link), isNull);
  });

  test('an X post opens as itself', () {
    final source = VideoSource.parse(
      'https://x.com/someone/status/2105700296760688790/video/1',
    );
    expect(
      source?.playerUri.toString(),
      'https://x.com/i/status/2105700296760688790',
    );
  });
}
