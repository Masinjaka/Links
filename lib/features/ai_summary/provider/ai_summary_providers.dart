import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:linkvault/core/database/providers/database_providers.dart';
import 'package:linkvault/features/ai_summary/domain/gemini_configuration.dart';
import 'package:linkvault/features/ai_summary/repository/ai_summary_store.dart';
import 'package:linkvault/features/ai_summary/repository/gemini_summary_client.dart';
import 'package:linkvault/features/ai_summary/service/ai_summary_service.dart';
import 'package:linkvault/features/cloud_sync/provider/cloud_sync_providers.dart';

final geminiConfigurationProvider = Provider<GeminiConfiguration>(
  (ref) => const GeminiConfiguration(),
);

final aiSummaryServiceProvider = Provider<AiSummaryService>((ref) {
  // Reading a page through the model takes longer than a metadata fetch.
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 8),
      sendTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 60),
    ),
  );
  ref.onDispose(dio.close);
  return AiSummaryService(
    client: GeminiSummaryClient(dio, ref.watch(geminiConfigurationProvider)),
    store: AiSummaryStore(ref.watch(appDatabaseProvider)),
    isSignedIn: () => ref.read(cloudSyncProvider)?.user != null,
  );
});
