import 'package:flutter_test/flutter_test.dart';
import 'package:linkvault/core/video/video_source.dart';

void main() {
  const id = '7677765504320277791';

  test('TikTok videos are recognised in the shapes people share them', () {
    for (final link in const [
      'https://www.tiktok.com/@notbadjuju/video/$id?_r=1&_t=ZS-99MY4vhbviJ',
      'https://www.tiktok.com/@/video/$id?_r=1',
      'https://tiktok.com/@notbadjuju/video/$id',
      'https://m.tiktok.com/v/$id.html',
      'https://www.tiktok.com/embed/v2/$id',
      'https://www.tiktok.com/player/v1/$id?autoplay=1',
    ]) {
      final source = VideoSource.parse(link);
      expect(source?.kind, VideoSourceKind.tiktok, reason: link);
      expect(source?.id, id, reason: link);
      expect(source?.portrait, isTrue, reason: link);
    }
  });

  test(
    'photo posts, profiles and short links are not videos by themselves',
    () {
      for (final link in const [
        'https://www.tiktok.com/@talal_butt01/photo/7665348384458427669',
        'https://www.tiktok.com/@notbadjuju',
        'https://www.tiktok.com/@notbadjuju/video/',
        'https://vt.tiktok.com/ZSVwUewh2/',
        'https://vm.tiktok.com/ZMabc123/',
        'https://www.tiktok.com/t/ZT8abc123/',
      ]) {
        expect(VideoSource.parse(link), isNull, reason: link);
      }
    },
  );

  test('a short link plays the video it redirected to', () {
    final source = VideoSource.resolve(
      'https://vt.tiktok.com/ZSVwUewh2/',
      canonical: 'https://www.tiktok.com/@notbadjuju/video/$id?_r=1',
    );
    expect(source?.kind, VideoSourceKind.tiktok);
    expect(source?.id, id);
    expect(
      VideoSource.resolve(
        'https://vt.tiktok.com/ZSbdxLBxG/',
        canonical:
            'https://www.tiktok.com/@talal_butt01/photo/7665348384458427669',
      ),
      isNull,
    );
  });

  test('TikTok plays through its embed player, without extras', () {
    final player = VideoSource.parse(
      'https://www.tiktok.com/@notbadjuju/video/$id',
    )!.playerUri;
    expect(player.host, 'www.tiktok.com');
    expect(player.path, '/player/v1/$id');
    expect(player.queryParameters, {
      'description': '0',
      'music_info': '0',
      'rel': '0',
    });
  });
}
