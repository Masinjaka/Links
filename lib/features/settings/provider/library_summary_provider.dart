import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:linkvault/core/database/providers/database_providers.dart';
import 'package:linkvault/features/settings/domain/library_summary.dart';
import 'package:linkvault/features/settings/provider/settings_providers.dart';

/// Counts for the library card at the top of Settings.
final librarySummaryProvider = StreamProvider.autoDispose<LibrarySummary>((
  ref,
) async* {
  await ref.watch(seedDatabaseProvider.future);
  yield* ref.watch(settingsRepositoryProvider).watchLibrarySummary();
});
