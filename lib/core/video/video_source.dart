/// Where a link's video can be played from: an embeddable provider page
/// (YouTube, Vimeo) or a direct media file.
enum VideoSourceKind { youtube, vimeo, file }

class VideoSource {
  const VideoSource._(this.kind, this.id, this.url);

  final VideoSourceKind kind;

  /// Provider video id (empty for direct files).
  final String id;

  /// The original link or media file address.
  final String url;

  static const _fileExtensions = {'mp4', 'm4v', 'mov', 'webm', 'm3u8'};
  static final _youtubeId = RegExp(r'^[\w-]{11}$');
  static final _vimeoId = RegExp(r'^\d{5,}$');

  /// Recognises the link itself first, then the page's advertised video
  /// (`og:video`); returns null when neither is playable.
  static VideoSource? resolve(String link, {String? advertised}) {
    return parse(link) ?? (advertised == null ? null : parse(advertised));
  }

  static VideoSource? parse(String raw) {
    final uri = Uri.tryParse(raw.trim());
    if (uri == null || !uri.hasScheme || !uri.scheme.startsWith('http')) {
      return null;
    }
    final host = uri.host.toLowerCase().replaceFirst('www.', '');
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    final youtube = _youtube(host, uri, segments);
    if (youtube != null) {
      return VideoSource._(VideoSourceKind.youtube, youtube, raw);
    }
    final vimeo = _vimeo(host, segments);
    if (vimeo != null) return VideoSource._(VideoSourceKind.vimeo, vimeo, raw);
    final last = segments.isEmpty ? '' : segments.last.toLowerCase();
    final dot = last.lastIndexOf('.');
    if (dot > 0 && _fileExtensions.contains(last.substring(dot + 1))) {
      return VideoSource._(VideoSourceKind.file, '', raw);
    }
    return null;
  }

  static String? _youtube(String host, Uri uri, List<String> segments) {
    String? id;
    if (host == 'youtu.be' && segments.isNotEmpty) {
      id = segments.first;
    } else if (host == 'youtube.com' ||
        host == 'm.youtube.com' ||
        host == 'youtube-nocookie.com' ||
        host == 'music.youtube.com') {
      if (segments.length >= 2 &&
          const {'embed', 'shorts', 'live', 'v'}.contains(segments.first)) {
        id = segments[1];
      } else {
        id = uri.queryParameters['v'];
      }
    }
    return id != null && _youtubeId.hasMatch(id) ? id : null;
  }

  static String? _vimeo(String host, List<String> segments) {
    if (host != 'vimeo.com' && host != 'player.vimeo.com') return null;
    for (final segment in segments.reversed) {
      if (_vimeoId.hasMatch(segment)) return segment;
    }
    return null;
  }

  /// Privacy-enhanced embed page for providers; the file itself otherwise.
  Uri get playerUri => switch (kind) {
    VideoSourceKind.youtube => Uri.parse(
      'https://www.youtube-nocookie.com/embed/$id?playsinline=1&rel=0',
    ),
    VideoSourceKind.vimeo => Uri.parse(
      'https://player.vimeo.com/video/$id?playsinline=1&dnt=1',
    ),
    VideoSourceKind.file => Uri.parse(url),
  };

  /// A thumbnail that needs no page fetch (YouTube only).
  String? get thumbnailUrl => kind == VideoSourceKind.youtube
      ? 'https://i.ytimg.com/vi/$id/hqdefault.jpg'
      : null;
}
