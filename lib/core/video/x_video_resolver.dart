import 'dart:math' as math;

import 'package:dio/dio.dart';

import 'package:linkvault/core/video/x_video.dart';

/// Finds an X post's video through the public post data X's own embeds
/// read, which lists it as plain mp4 files (X pages don't advertise their
/// videos, and X has no embeddable player of its own).
class XVideoResolver {
  const XVideoResolver(this._dio);

  final Dio _dio;

  static const endpoint = 'https://cdn.syndication.twimg.com/tweet-result';

  /// Sharpest file still light enough to stream on a phone.
  static const maxBitrate = 2500000;

  /// The post's video, or null when it has none.
  Future<XVideo?> resolve(String postId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      endpoint,
      queryParameters: {'id': postId, 'lang': 'en', 'token': _token(postId)},
      options: Options(responseType: ResponseType.json),
    );
    return pick(response.data);
  }

  /// The video in a post's data: its mp4 closest to [maxBitrate] (from
  /// below; the lightest when all are heavier).
  static XVideo? pick(Map<String, dynamic>? post) {
    final media = post?['mediaDetails'];
    if (media is! List) return null;
    for (final item in media.whereType<Map<String, dynamic>>()) {
      final info = item['video_info'];
      if (info is! Map<String, dynamic>) continue;
      final files = [
        for (final variant in (info['variants'] as List? ?? const []))
          if (variant is Map<String, dynamic> &&
              variant['content_type'] == 'video/mp4' &&
              variant['url'] is String)
            variant,
      ]..sort((a, b) => _bitrate(a).compareTo(_bitrate(b)));
      if (files.isEmpty) continue;
      final light = files.where((file) => _bitrate(file) <= maxBitrate);
      final file = light.isEmpty ? files.first : light.last;
      final url = Uri.tryParse(file['url'] as String);
      if (url == null) continue;
      return XVideo(url: url, aspectRatio: _aspectRatio(info['aspect_ratio']));
    }
    return null;
  }

  static int _bitrate(Map<String, dynamic> file) =>
      (file['bitrate'] as num?)?.toInt() ?? 0;

  static double _aspectRatio(Object? ratio) {
    if (ratio is List && ratio.length == 2) {
      final [width, height] = ratio;
      if (width is num && height is num && width > 0 && height > 0) {
        return width / height;
      }
    }
    return 16 / 9;
  }

  /// Embeds send a token derived from the post id; X only checks that one
  /// is there, so this follows the same recipe without its last digits.
  static String _token(String postId) {
    final value = (double.tryParse(postId) ?? 0) / 1e15 * math.pi;
    final whole = value.floor();
    var fraction = value - whole;
    final digits = StringBuffer(whole.toRadixString(36));
    for (var i = 0; i < 8 && fraction > 0; i++) {
      fraction *= 36;
      final digit = fraction.floor();
      digits.write(digit.toRadixString(36));
      fraction -= digit;
    }
    return digits.toString().replaceAll('0', '');
  }
}
