import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import 'package:linkvault/core/video/video_source.dart';
import 'package:linkvault/features/add_link/repository/add_link_metadata.dart';
import 'package:linkvault/features/add_link/repository/html_metadata_parser.dart';
import 'package:linkvault/features/add_link/repository/response_body_decoder.dart';
import 'package:linkvault/features/add_link/repository/youtube_metadata_reader.dart';
import 'package:linkvault/features/feed/repository/link_repository_utils.dart';

export 'package:linkvault/features/add_link/repository/add_link_metadata.dart';

abstract interface class AddLinkMetadataRepository {
  Future<AddLinkMetadata> fetch(String rawUrl);
}

class DioAddLinkMetadataRepository implements AddLinkMetadataRepository {
  const DioAddLinkMetadataRepository(this._dio);

  final Dio _dio;
  static const _parser = HtmlMetadataParser();
  static const _decoder = ResponseBodyDecoder();

  /// Metadata lives in `<head>`; nothing past this is ever parsed, so large
  /// pages and media files are not downloaded in full.
  static const _maxBytes = 768 * 1024;

  @override
  Future<AddLinkMetadata> fetch(String rawUrl) async {
    final url = normalizeUrl(rawUrl);
    final source = VideoSource.parse(url);
    if (source?.kind == VideoSourceKind.youtube) {
      return YoutubeMetadataReader(_dio).read(url, source!);
    }
    final response = await _dio.get<ResponseBody>(
      url,
      options: Options(
        responseType: ResponseType.stream,
        headers: const {
          'Accept': 'text/html,application/xhtml+xml;q=0.9,*/*;q=0.8',
        },
      ),
    );
    final contentType = response.headers.value('content-type');
    final isPage = _parser.contentType(contentType) == 'webpage';
    final stream = response.data?.stream;
    final bytes = stream == null
        ? Uint8List(0)
        : isPage
        ? await _readCapped(stream)
        : await _discard(stream);
    return _parser.parse(
      url: url,
      responseUrl: response.realUri,
      contentTypeHeader: contentType,
      body: isPage ? _decoder.decode(bytes, contentType: contentType) : '',
    );
  }

  static Future<Uint8List> _readCapped(Stream<Uint8List> stream) async {
    final builder = BytesBuilder(copy: false);
    final done = Completer<void>();
    late final StreamSubscription<Uint8List> subscription;
    subscription = stream.listen(
      (chunk) {
        builder.add(chunk);
        if (builder.length >= _maxBytes && !done.isCompleted) {
          done.complete();
          unawaited(subscription.cancel());
        }
      },
      onError: (Object error, StackTrace trace) {
        if (!done.isCompleted) done.completeError(error, trace);
      },
      onDone: () {
        if (!done.isCompleted) done.complete();
      },
      cancelOnError: true,
    );
    await done.future;
    return builder.takeBytes();
  }

  static Future<Uint8List> _discard(Stream<Uint8List> stream) async {
    await stream.listen(null).cancel();
    return Uint8List(0);
  }
}
