/// X (formerly Twitter) posts, which may carry a video:
/// `/<user>/status/<id>` (with `/video/1` or a query after it),
/// `/i/status/<id>` or `/i/web/status/<id>`, on x.com or twitter.com.
abstract final class XVideoLink {
  static const _hosts = {
    'x.com',
    'mobile.x.com',
    'twitter.com',
    'mobile.twitter.com',
  };
  static final _postId = RegExp(r'^\d{5,25}$');

  /// The post's id, or null when [host] and [segments] aren't an X post.
  static String? postId(String host, List<String> segments) {
    if (!_hosts.contains(host)) return null;
    final status = segments.indexOf('status');
    if (status < 0 || status + 1 >= segments.length) return null;
    final id = segments[status + 1];
    return _postId.hasMatch(id) ? id : null;
  }

  /// A post's picture is its video's first frame (`…video_thumb…`) only
  /// when the post carries a video (or an animated GIF).
  static bool showsVideo(String? picture) =>
      picture != null && picture.contains('video_thumb');

  /// The post itself, for opening it outside the app.
  static Uri postUri(String id) => Uri.https('x.com', '/i/status/$id');
}
