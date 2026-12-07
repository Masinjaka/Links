import 'package:linkvault/core/video/facebook_video_link.dart';
import 'package:linkvault/core/video/tiktok_video_link.dart';
import 'package:linkvault/core/video/x_video_link.dart';

/// Where a link's video can be played from: an embeddable provider page
/// (YouTube, Vimeo, Facebook, TikTok), an X post (whose video files are
/// looked up when it plays) or a direct media file.
enum VideoSourceKind { youtube, vimeo, facebook, tiktok, x, file }

class VideoSource {
  const VideoSource._(this.kind, this.id, this.url, {this.portrait = false});

  final VideoSourceKind kind;

  /// Provider video id, or the X post's (empty for direct files and
  /// Facebook share links).
  final String id;

  /// The original link or media file address.
  final String url;

  /// Filmed upright (YouTube Shorts, Facebook reels, TikTok): shown 9:16.
  final bool portrait;

  static const _fileExtensions = {'mp4', 'm4v', 'mov', 'webm', 'm3u8'};
  static final _youtubeId = RegExp(r'^[\w-]{11}$');
  static final _vimeoId = RegExp(r'^\d{5,}$');

  /// Recognises the link itself first, then where it led ([canonical]),
  /// then the page's advertised video (`og:video`); null when none plays.
  /// A Facebook share link gives way to the video it redirected to. An X
  /// post only plays when its [picture] is a video's frame.
  static VideoSource? resolve(
    String link, {
    String? advertised,
    String? canonical,
    String? picture,
  }) {
    final direct = parse(link);
    if (direct?.kind == VideoSourceKind.x) {
      return XVideoLink.showsVideo(picture) ? direct : null;
    }
    if (direct != null && !direct._isFacebookShare) return direct;
    final target = _tryParse(canonical) ?? _tryParse(advertised);
    // A reel's share link keeps it upright, wherever it redirected.
    if (target != null && direct != null && direct.portrait) {
      return VideoSource._(target.kind, target.id, target.url, portrait: true);
    }
    return target ?? direct;
  }

  static VideoSource? _tryParse(String? raw) {
    final source = raw == null ? null : parse(raw);
    return source == null || source._isFacebookShare ? null : source;
  }

  bool get _isFacebookShare => kind == VideoSourceKind.facebook && id.isEmpty;

  static VideoSource? parse(String raw) {
    final uri = Uri.tryParse(raw.trim());
    if (uri == null || !uri.hasScheme || !uri.scheme.startsWith('http')) {
      return null;
    }
    final host = uri.host.toLowerCase().replaceFirst('www.', '');
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    final youtube = _youtube(host, uri, segments);
    if (youtube != null) {
      return VideoSource._(
        VideoSourceKind.youtube,
        youtube,
        raw,
        portrait: segments.first == 'shorts',
      );
    }
    final vimeo = _vimeo(host, segments);
    if (vimeo != null) return VideoSource._(VideoSourceKind.vimeo, vimeo, raw);
    final facebook = FacebookVideoLink.parse(uri, segments);
    if (facebook != null) {
      return VideoSource._(
        VideoSourceKind.facebook,
        facebook.id,
        raw,
        portrait: facebook.portrait,
      );
    }
    final tiktok = TikTokVideoLink.videoId(host, segments);
    if (tiktok != null) {
      return VideoSource._(VideoSourceKind.tiktok, tiktok, raw, portrait: true);
    }
    final post = XVideoLink.postId(host, segments);
    if (post != null) return VideoSource._(VideoSourceKind.x, post, raw);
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

  /// Privacy-enhanced embed page for providers, the post itself for X (its
  /// files are looked up apart), the file itself otherwise.
  Uri get playerUri => switch (kind) {
    VideoSourceKind.youtube => Uri.parse(
      'https://www.youtube-nocookie.com/embed/$id?playsinline=1&rel=0',
    ),
    VideoSourceKind.vimeo => Uri.parse(
      'https://player.vimeo.com/video/$id?playsinline=1&dnt=1',
    ),
    VideoSourceKind.facebook => FacebookVideoLink.playerUri(id, url),
    VideoSourceKind.tiktok => TikTokVideoLink.playerUri(id),
    VideoSourceKind.x => XVideoLink.postUri(id),
    VideoSourceKind.file => Uri.parse(url),
  };

  /// A thumbnail that needs no page fetch (YouTube only).
  String? get thumbnailUrl => kind == VideoSourceKind.youtube
      ? 'https://i.ytimg.com/vi/$id/hqdefault.jpg'
      : null;
}
