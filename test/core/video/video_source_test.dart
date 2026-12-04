import 'package:flutter_test/flutter_test.dart';
import 'package:linkvault/core/video/video_source.dart';

void main() {
  test('recognises YouTube links in their common shapes', () {
    for (final link in const [
      'https://www.youtube.com/watch?v=aqz-KE-bpKQ&t=3',
      'https://youtu.be/aqz-KE-bpKQ',
      'https://m.youtube.com/shorts/aqz-KE-bpKQ',
      'https://www.youtube.com/embed/aqz-KE-bpKQ',
    ]) {
      final source = VideoSource.parse(link);
      expect(source?.kind, VideoSourceKind.youtube, reason: link);
      expect(source?.id, 'aqz-KE-bpKQ');
    }
    expect(
      VideoSource.parse('https://youtu.be/aqz-KE-bpKQ')!.playerUri.host,
      'www.youtube-nocookie.com',
    );
  });

  test('recognises Vimeo pages and players', () {
    expect(VideoSource.parse('https://vimeo.com/76979871')?.id, '76979871');
    expect(
      VideoSource.parse('https://player.vimeo.com/video/76979871?h=8')?.kind,
      VideoSourceKind.vimeo,
    );
  });

  test('recognises direct media files and ignores ordinary pages', () {
    expect(
      VideoSource.parse('https://cdn.example.com/a/Big%20Bunny.MP4')?.kind,
      VideoSourceKind.file,
    );
    expect(VideoSource.parse('https://www.youtube.com/feed/trending'), isNull);
    expect(VideoSource.parse('https://flutter.dev/'), isNull);
    expect(VideoSource.parse('javascript:alert(1)'), isNull);
  });

  test('falls back to the page-advertised video', () {
    final source = VideoSource.resolve(
      'https://example.com/post',
      advertised: 'https://player.vimeo.com/video/76979871',
    );
    expect(source?.kind, VideoSourceKind.vimeo);
  });
}
