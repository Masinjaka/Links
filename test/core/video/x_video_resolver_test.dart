import 'package:flutter_test/flutter_test.dart';
import 'package:linkvault/core/video/x_video_resolver.dart';

Map<String, dynamic> _post(List<int> bitrates, {List<int>? ratio}) => {
  'mediaDetails': [
    {
      'type': 'video',
      'video_info': {
        'aspect_ratio': ?ratio,
        'variants': [
          {
            'content_type': 'application/x-mpegURL',
            'url': 'https://video.twimg.com/v/pl/list.m3u8',
          },
          for (final bitrate in bitrates)
            {
              'content_type': 'video/mp4',
              'bitrate': bitrate,
              'url': 'https://video.twimg.com/v/$bitrate.mp4',
            },
        ],
      },
    },
  ],
};

void main() {
  test('picks the sharpest mp4 still light enough to stream', () {
    final video = XVideoResolver.pick(
      _post([8768000, 432000, 1280000, 832000], ratio: [9, 16]),
    );
    expect(video?.url.toString(), 'https://video.twimg.com/v/1280000.mp4');
    expect(video?.aspectRatio, 9 / 16);
  });

  test('takes the lightest mp4 when every one is heavy', () {
    final video = XVideoResolver.pick(_post([9000000, 6000000]));
    expect(video?.url.toString(), 'https://video.twimg.com/v/6000000.mp4');
    expect(video?.aspectRatio, 16 / 9);
  });

  test('a post without a video has none', () {
    expect(XVideoResolver.pick({'mediaDetails': <Object>[]}), isNull);
    expect(XVideoResolver.pick({'text': 'hello'}), isNull);
    expect(XVideoResolver.pick(_post([])), isNull);
    expect(XVideoResolver.pick(null), isNull);
  });
}
