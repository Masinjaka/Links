import 'package:flutter/material.dart';

import 'package:linkvault/features/feed/presentation/widgets/focus_link_card.dart';
import 'package:linkvault/features/feed/presentation/widgets/link_card_display_formatters.dart';
import 'package:linkvault/features/feed/repository/link_entities.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_carousel.dart';

/// A collection's links in the Links tab's focus list: the focused card
/// opens up with its picture and colour, the others stay compact.
class CollectionLinksList extends StatelessWidget {
  const CollectionLinksList({
    super.key,
    required this.links,
    required this.onOpen,
    required this.onSelect,
    required this.onFavourite,
    required this.onPin,
    this.selectionMode = false,
    this.selectedIds = const {},
  });

  final List<LinkWithTags> links;
  final ValueChanged<LinkWithTags> onOpen;
  final ValueChanged<LinkWithTags> onSelect;
  final ValueChanged<LinkWithTags> onFavourite;
  final ValueChanged<LinkWithTags> onPin;
  final bool selectionMode;
  final Set<int> selectedIds;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
      child: FocusCarousel(
        key: const Key('collection-links-list'),
        itemCount: links.length,
        imageUrlOf: (index) => linkPreviewImageUrl(links[index]),
        itemBuilder: (context, index, state) {
          final link = links[index];
          return FocusLinkCard(
            key: ValueKey('collection-detail-link-${link.link.id}'),
            link: link,
            state: state,
            onOpen: () => selectionMode ? onSelect(link) : onOpen(link),
            onLongPress: () => onSelect(link),
            onFavourite: () => onFavourite(link),
            onPin: () => onPin(link),
            selectionMode: selectionMode,
            selected: selectedIds.contains(link.link.id),
          );
        },
      ),
    );
  }
}
