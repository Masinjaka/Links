import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:linkvault/features/feed/provider/feed_filter_providers.dart';
import 'package:linkvault/features/feed/provider/feed_providers.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/widgets/compact_pill_button.dart';
import 'package:linkvault/shared/presentation/widgets/library_empty_state.dart';

/// Shown when the feed has nothing to list: either there are no links yet,
/// or the search and filters hide all of them, which offers to clear them.
class FeedEmptyState extends ConsumerWidget {
  const FeedEmptyState({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = linkVaultLocalizationsOf(context);
    final filtered =
        ref.watch(feedSearchQueryProvider).trim().isNotEmpty ||
        ref.watch(selectedFeedFilterProvider) != allAssetsFilter ||
        ref.watch(advancedFeedFilterStateProvider).activeCount > 0;
    return SizedBox(
      key: const Key('feed-empty-state'),
      height: MediaQuery.sizeOf(context).height * .58,
      child: filtered
          ? LibraryEmptyState(
              title: localizations.noMatchingLinks,
              subtitle: localizations.tryAnotherSearch,
              action: CompactPillButton(
                key: const Key('feed-clear-filters'),
                label: localizations.clearFilters,
                icon: Icons.filter_alt_off_rounded,
                tone: CompactPillTone.surface,
                height: 36,
                onPressed: () => _clear(ref),
              ),
            )
          : LibraryEmptyState(
              title: localizations.noLinksYet,
              subtitle: localizations.startByAddingSome,
            ),
    );
  }

  static void _clear(WidgetRef ref) {
    ref.read(feedSearchQueryProvider.notifier).update('');
    ref.read(selectedFeedFilterProvider.notifier).select(allAssetsFilter);
    ref.read(advancedFeedFilterStateProvider.notifier).clear();
  }
}
