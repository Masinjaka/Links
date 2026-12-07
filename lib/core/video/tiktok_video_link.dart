/// TikTok videos: `/@<user>/video/<id>`, `/embed/v2/<id>`,
/// `/player/v1/<id>` or `m.tiktok.com/v/<id>.html`. Short share links
/// (`vm.`/`vt.tiktok.com/…`, `/t/…`) only redirect, so they play through
/// the address they led to; photo posts (`/photo/<id>`) aren't videos.
abstract final class TikTokVideoLink {
  static const _hosts = {'tiktok.com', 'm.tiktok.com'};
  static final _videoId = RegExp(r'^\d{10,25}$');

  /// The video's id, or null when [host] and [segments] aren't a video.
  static String? videoId(String host, List<String> segments) {
    if (!_hosts.contains(host) || segments.length < 2) return null;
    final String id;
    if (segments.first == 'v') {
      id = segments[1].replaceFirst(RegExp(r'\.html$'), '');
    } else if (segments.first == 'embed' || segments.first == 'player') {
      id = segments.last;
    } else {
      final video = segments.indexOf('video');
      if (video < 0 || video + 1 >= segments.length) return null;
      id = segments[video + 1];
    }
    return _videoId.hasMatch(id) ? id : null;
  }

  /// TikTok's embeddable player, without the caption, the sound's name or
  /// suggested videos at the end.
  static Uri playerUri(String id) => Uri.https(
    'www.tiktok.com',
    '/player/v1/$id',
    const {'description': '0', 'music_info': '0', 'rel': '0'},
  );
}
