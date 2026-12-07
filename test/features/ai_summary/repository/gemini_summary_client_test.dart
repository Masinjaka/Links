import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/features/ai_summary/domain/ai_summary_failure.dart';
import 'package:linkvault/features/ai_summary/domain/gemini_configuration.dart';
import 'package:linkvault/features/ai_summary/repository/gemini_summary_client.dart';

void main() {
  test('joins the first candidate text and strips markdown emphasis', () {
    final text = GeminiSummaryClient.parse({
      'candidates': [
        {
          'content': {
            'parts': [
              {'text': '**Flutter** builds apps.\n'},
              {'text': '• One codebase'},
            ],
          },
        },
      ],
    });
    expect(text, 'Flutter builds apps.\n• One codebase');
  });

  test('treats unreadable pages and empty answers as no summary', () {
    expect(GeminiSummaryClient.parse(null), isEmpty);
    expect(GeminiSummaryClient.parse({'candidates': []}), isEmpty);
    expect(
      GeminiSummaryClient.parse({
        'candidates': [
          {
            'content': {
              'parts': [
                {'text': 'NO_ACCESS'},
              ],
            },
          },
        ],
      }),
      isEmpty,
    );
  });

  test('leaves room for the answer after the model thinks', () {
    final config = GeminiSummaryClient.generationConfig;
    expect(config['maxOutputTokens'], greaterThanOrEqualTo(2048));
    expect(config['thinkingConfig'], {'thinkingLevel': 'low'});
  });

  test('prompt names the page and the answer language', () {
    final prompt = GeminiSummaryClient.prompt(
      url: 'https://flutter.dev',
      title: 'Flutter',
      language: 'fr',
    );
    expect(prompt, contains('https://flutter.dev'));
    expect(prompt, contains('"fr"'));
  });

  test('builds without a key report the feature as unavailable', () async {
    // Tests run without --dart-define, so no key is configured.
    final client = GeminiSummaryClient(Dio(), const GeminiConfiguration());
    await expectLater(
      client.summarize(url: 'https://a.b', title: 'A', language: 'en'),
      throwsA(
        isA<AiSummaryFailure>().having(
          (failure) => failure.reason,
          'reason',
          AiSummaryFailureReason.unavailable,
        ),
      ),
    );
  });
}
