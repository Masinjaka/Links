import 'package:linkvault/features/ai_summary/domain/ai_summary_failure.dart';
import 'package:linkvault/features/ai_summary/repository/ai_summary_store.dart';
import 'package:linkvault/features/ai_summary/repository/gemini_summary_client.dart';
import 'package:linkvault/features/feed/repository/link_entities.dart';

/// Generates and stores a link's TL;DR, only for signed-in users.
class AiSummaryService {
  const AiSummaryService({
    required this.client,
    required this.store,
    required this.isSignedIn,
  });

  final GeminiSummaryClient client;
  final AiSummaryStore store;
  final bool Function() isSignedIn;

  Future<void> generate(LinkWithTags link, {required String language}) async {
    if (!isSignedIn()) {
      throw const AiSummaryFailure(AiSummaryFailureReason.signedOut);
    }
    final item = link.link;
    final summary = await client.summarize(
      url: item.displayUrl,
      title: item.title,
      language: language,
    );
    await store.save(linkId: item.id, title: item.title, summary: summary);
  }
}
