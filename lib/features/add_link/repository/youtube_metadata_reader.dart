import 'package:dio/dio.dart';

import 'package:linkvault/core/text/html_text_cleaner.dart';
import 'package:linkvault/core/video/video_source.dart';
import 'package:linkvault/features/add_link/repository/add_link_metadata.dart';
import 'package:linkvault/features/add_link/repository/html_metadata_parser.dart';

/// YouTube answers page fetches with a consent wall, so its metadata comes
/// from the public oEmbed endpoint and the static thumbnail host instead.
class YoutubeMetadataReader {
  const YoutubeMetadataReader(this._dio);

  final Dio _dio;
  static const _text = HtmlTextCleaner();
  static const _parser = HtmlMetadataParser();

  Future<AddLinkMetadata> read(String url, VideoSource source) async {
    Map<String, dynamic>? data;
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        'https://www.youtube.com/oembed',
        queryParameters: {'url': url, 'format': 'json'},
        options: Options(responseType: ResponseType.json),
      );
      data = response.data;
    } on DioException {
      data = null; // Private or removed videos still get a thumbnail.
    }
    final uri = Uri.parse(url);
    return AddLinkMetadata(
      url: url,
      host: _parser.displayHost(uri),
      title: _text.line(data?['title'] as String?) ?? _parser.displayHost(uri),
      description: '',
      imageUrl: source.thumbnailUrl,
      siteIconUrl: _parser.faviconUrl(uri),
      canonicalUrl: url,
      contentType: 'video',
      videoUrl: url,
    );
  }
}
