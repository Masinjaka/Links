import 'package:flutter_test/flutter_test.dart';
import 'package:linkvault/core/video/video_source.dart';

void main() {
  test('Shorts and reels are upright; ordinary videos are not', () {
    for (final link in const [
      'https://www.youtube.com/shorts/aqz-KE-bpKQ',
      'https://web.facebook.com/reel/516921304760687/',
      'https://www.facebook.com/share/r/19dVKrY4T4/',
    ]) {
      expect(VideoSource.parse(link)?.portrait, isTrue, reason: link);
    }
    for (final link in const [
      'https://www.youtube.com/watch?v=aqz-KE-bpKQ',
      'https://youtu.be/aqz-KE-bpKQ',
      'https://web.facebook.com/page/videos/1117428294083637/',
      'https://www.facebook.com/share/v/1DjAqhLWVR/',
      'https://vimeo.com/76979871',
    ]) {
      expect(VideoSource.parse(link)?.portrait, isFalse, reason: link);
    }
  });

  test('a reel share link stays upright after its redirect', () {
    final source = VideoSource.resolve(
      'https://www.facebook.com/share/r/19dVKrY4T4/',
      canonical: 'https://web.facebook.com/page/videos/2153917318852479/',
    );
    expect(source?.id, '2153917318852479');
    expect(source?.portrait, isTrue);
  });
}
