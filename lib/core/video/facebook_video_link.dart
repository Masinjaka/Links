/// Facebook video links, in the shapes people share them.
///
/// A link names its video directly (`/watch?v=`, `/<page>/videos/<id>`,
/// `/reel/<id>`) or through a short share address (`/share/v/…`,
/// `/share/r/…`, `fb.watch/…`) that only redirects to it.
class FacebookVideoLink {
  const FacebookVideoLink._(this.id, {this.portrait = false});

  /// The video's id; empty for share addresses, whose video is only known
  /// once the redirect has been followed (the link's canonical address).
  final String id;

  bool get isShare => id.isEmpty;

  /// A reel (`/reel/…`, `/share/r/…`): filmed upright.
  final bool portrait;

  static final _videoId = RegExp(r'^\d{5,}$');
  static const _hosts = {
    'facebook.com',
    'www.facebook.com',
    'web.facebook.com',
    'm.facebook.com',
    'mbasic.facebook.com',
  };

  static FacebookVideoLink? parse(Uri uri, List<String> segments) {
    final host = uri.host.toLowerCase();
    if (host == 'fb.watch') {
      return segments.isEmpty ? null : const FacebookVideoLink._('');
    }
    if (!_hosts.contains(host) || segments.isEmpty) return null;
    final first = segments.first.toLowerCase();
    if (first == 'share' && segments.length >= 3) {
      final kind = segments[1].toLowerCase();
      return switch (kind) {
        'v' => const FacebookVideoLink._(''),
        'r' => const FacebookVideoLink._('', portrait: true),
        _ => null,
      };
    }
    String? id;
    if (first == 'watch' || first == 'video.php') {
      id = uri.queryParameters['v'];
    } else if (first == 'reel' && segments.length >= 2) {
      id = segments[1];
    } else {
      final videos = segments.indexOf('videos');
      if (videos >= 0) {
        // `/<page>/videos/<id>` or `/<page>/videos/<slug>/<id>`.
        id = segments
            .skip(videos + 1)
            .lastWhere(_videoId.hasMatch, orElse: () => '');
      }
    }
    if (id == null || !_videoId.hasMatch(id)) return null;
    return FacebookVideoLink._(id, portrait: first == 'reel');
  }

  /// Facebook's embeddable player for [link] (the original address when
  /// the video id isn't known).
  static Uri playerUri(String id, String link) {
    final href = id.isEmpty ? link : 'https://www.facebook.com/watch/?v=$id';
    return Uri.https('www.facebook.com', '/plugins/video.php', {
      'href': href,
      'show_text': 'false',
    });
  }
}
