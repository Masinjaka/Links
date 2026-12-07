import 'package:dio/dio.dart';

import 'package:linkvault/features/ai_summary/domain/ai_summary_failure.dart';
import 'package:linkvault/features/ai_summary/domain/gemini_configuration.dart';

/// Asks Gemini to read a page (URL context tool) and return a short TL;DR.
class GeminiSummaryClient {
  const GeminiSummaryClient(this._dio, this._configuration);

  final Dio _dio;
  final GeminiConfiguration _configuration;

  /// The model thinks before it answers and thinking spends output tokens:
  /// with 512 it used them all and returned no text. Keep thinking brief
  /// and leave room for the TL;DR itself.
  static const generationConfig = {
    'temperature': .3,
    'maxOutputTokens': 2048,
    'thinkingConfig': {'thinkingLevel': 'low'},
  };

  static const _endpoint =
      'https://generativelanguage.googleapis.com/v1beta/models';

  Future<String> summarize({
    required String url,
    required String title,
    required String language,
  }) async {
    if (!_configuration.isConfigured) {
      throw const AiSummaryFailure(AiSummaryFailureReason.unavailable);
    }
    final Response<Map<String, dynamic>> response;
    try {
      response = await _dio.post<Map<String, dynamic>>(
        '$_endpoint/${_configuration.model}:generateContent',
        options: Options(
          headers: {'x-goog-api-key': _configuration.apiKey},
          responseType: ResponseType.json,
        ),
        data: {
          'contents': [
            {
              'parts': [
                {'text': prompt(url: url, title: title, language: language)},
              ],
            },
          ],
          'tools': [
            {'url_context': <String, dynamic>{}},
          ],
          'generationConfig': generationConfig,
        },
      );
    } on DioException catch (error) {
      throw AiSummaryFailure(_reason(error));
    }
    final text = parse(response.data);
    if (text.isEmpty) {
      throw const AiSummaryFailure(AiSummaryFailureReason.failed);
    }
    return text;
  }

  static String prompt({
    required String url,
    required String title,
    required String language,
  }) {
    return 'Read $url ("$title") and write a TL;DR of its key takeaways for '
        'someone deciding whether to read it. Answer in language "$language". '
        'Start with one plain sentence, then 3 to 5 short lines that each '
        'begin with "• ". Plain text only: no markdown, no headings, no '
        'links, under 120 words. If the page cannot be read, reply with '
        'exactly NO_ACCESS.';
  }

  /// Joins the text parts of the first candidate; empty when the model
  /// could not read the page.
  static String parse(Map<String, dynamic>? data) {
    final candidates = data?['candidates'];
    if (candidates is! List || candidates.isEmpty) return '';
    final parts = (candidates.first as Map?)?['content']?['parts'];
    if (parts is! List) return '';
    final text = parts
        .whereType<Map>()
        .map((part) => part['text'])
        .whereType<String>()
        .join()
        .replaceAll(RegExp(r'\*\*|__|^#+\s*', multiLine: true), '')
        .trim();
    return text == 'NO_ACCESS' ? '' : text;
  }

  static AiSummaryFailureReason _reason(DioException error) {
    return switch (error.type) {
      DioExceptionType.connectionError ||
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout => AiSummaryFailureReason.offline,
      _
          when error.response?.statusCode == 403 ||
              error.response?.statusCode == 400 &&
                  '${error.response?.data}'.contains('API_KEY') =>
        AiSummaryFailureReason.unavailable,
      _ => AiSummaryFailureReason.failed,
    };
  }
}
