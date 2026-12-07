import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:linkvault/features/collections/presentation/widget/collection_links_board.dart';
import 'package:linkvault/features/collections/provider/collection_view_provider.dart';
import 'package:linkvault/features/feed/presentation/widgets/feed_empty_state.dart';
import 'package:linkvault/features/feed/presentation/widgets/feed_links_carousel.dart';
import 'package:linkvault/features/feed/repository/link_entities.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_list_skeleton.dart';

/// The feed's links in the chosen [view]: the focus carousel or the same
/// two-column board as a collection. Also its loading, empty and error
/// states.
class FeedLinksContent extends StatelessWidget {
  const FeedLinksContent({
    super.key,
    required this.links,
    required this.view,
    required this.selectionMode,
    required this.selectedIds,
    required this.onOpen,
    required this.onSelect,
    required this.onFavourite,
    required this.onPin,
  });

  final AsyncValue<List<LinkWithTags>> links;
  final CollectionLinksView view;
  final bool selectionMode;
  final Set<int> selectedIds;
  final ValueChanged<LinkWithTags> onOpen;
  final ValueChanged<LinkWithTags> onSelect;
  final ValueChanged<LinkWithTags> onFavourite;
  final ValueChanged<LinkWithTags> onPin;

  /// The carousel's sides; the board keeps its own.
  static const _inset = EdgeInsets.fromLTRB(24, 8, 24, 0);

  @override
  Widget build(BuildContext context) {
    return links.when(
      skipLoadingOnReload: true,
      data: (items) {
        if (items.isEmpty) {
          return const Padding(
            padding: _inset,
            child: SingleChildScrollView(child: FeedEmptyState()),
          );
        }
        return switch (view) {
          CollectionLinksView.board => Padding(
            padding: const EdgeInsets.only(top: 8),
            child: CollectionLinksBoard(
              links: items,
              selectionMode: selectionMode,
              selectedIds: selectedIds,
              // Clears the navigation bar, or the selection actions.
              bottomPadding:
                  MediaQuery.paddingOf(context).bottom +
                  (selectionMode ? 110 : 24),
              onOpen: onOpen,
              onSelect: onSelect,
            ),
          ),
          CollectionLinksView.list => Padding(
            padding: _inset,
            child: FeedLinksCarousel(
              items: items,
              selectionMode: selectionMode,
              selectedIds: selectedIds,
              onOpen: onOpen,
              onSelect: onSelect,
              onFavourite: onFavourite,
              onPin: onPin,
            ),
          ),
        };
      },
      error: (_, _) => Padding(
        padding: _inset,
        child: Text(
          linkVaultLocalizationsOf(context).databaseError,
          style: Theme.of(context).textTheme.labelLarge,
        ),
      ),
      loading: () => const Padding(padding: _inset, child: FocusListSkeleton()),
    );
  }
}
