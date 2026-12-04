import 'package:flutter/material.dart';

import 'package:linkvault/features/collections/presentation/widget/collection_links_board.dart';
import 'package:linkvault/features/collections/presentation/widget/collection_links_list.dart';
import 'package:linkvault/features/collections/provider/collection_view_provider.dart';
import 'package:linkvault/features/feed/repository/link_entities.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/widgets/library_empty_state.dart';

/// A collection's links in the chosen [view], or its empty state.
class CollectionLinksContent extends StatelessWidget {
  const CollectionLinksContent({
    super.key,
    required this.links,
    required this.view,
    required this.onOpen,
    required this.onSelect,
    required this.onFavourite,
    required this.onPin,
    required this.selectionMode,
    required this.selectedIds,
    required this.bottomPadding,
  });

  final List<LinkWithTags> links;
  final CollectionLinksView view;
  final ValueChanged<LinkWithTags> onOpen;
  final ValueChanged<LinkWithTags> onSelect;
  final ValueChanged<LinkWithTags> onFavourite;
  final ValueChanged<LinkWithTags> onPin;
  final bool selectionMode;
  final Set<int> selectedIds;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    if (links.isEmpty) {
      final text = linkVaultLocalizationsOf(context);
      return LibraryEmptyState(
        key: const Key('collection-empty-state'),
        title: text.noLinksYet,
        subtitle: text.startByAddingSome,
      );
    }
    return switch (view) {
      CollectionLinksView.board => CollectionLinksBoard(
        links: links,
        selectionMode: selectionMode,
        selectedIds: selectedIds,
        bottomPadding: bottomPadding,
        onOpen: onOpen,
        onSelect: onSelect,
      ),
      CollectionLinksView.list => CollectionLinksList(
        links: links,
        selectionMode: selectionMode,
        selectedIds: selectedIds,
        onOpen: onOpen,
        onSelect: onSelect,
        onFavourite: onFavourite,
        onPin: onPin,
      ),
    };
  }
}
