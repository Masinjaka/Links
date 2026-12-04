/// Gemini settings baked in at build time. The key is injected from
/// Infisical (`GEMINI_API_KEY`) through `--dart-define`; see
/// `scripts/flutter_with_secrets.sh`.
class GeminiConfiguration {
  const GeminiConfiguration();

  String get apiKey => const String.fromEnvironment('GEMINI_API_KEY');

  /// Most recent free-tier model with URL-context support.
  String get model => const String.fromEnvironment(
    'GEMINI_MODEL',
    defaultValue: 'gemini-4-hydrogen',
  );

  bool get isConfigured => apiKey.isNotEmpty;
}
