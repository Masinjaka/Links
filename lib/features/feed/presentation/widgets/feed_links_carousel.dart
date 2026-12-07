import 'package:flutter/material.dart';

import 'package:linkvault/features/feed/presentation/widgets/focus_link_card.dart';
import 'package:linkvault/features/feed/presentation/widgets/link_card_display_formatters.dart';
import 'package:linkvault/features/feed/repository/link_entities.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_carousel.dart';

/// The feed as a focus carousel; pinned links come first (repository order).
class FeedLinksCarousel extends StatelessWidget {
  const FeedLinksCarousel({
    super.key,
    required this.items,
    required this.selectionMode,
    required this.selectedIds,
    required this.onOpen,
    required this.onSelect,
    required this.onFavourite,
    required this.onPin,
  });

  final List<LinkWithTags> items;
  final bool selectionMode;
  final Set<int> selectedIds;
  final ValueChanged<LinkWithTags> onOpen;
  final ValueChanged<LinkWithTags> onSelect;
  final ValueChanged<LinkWithTags> onFavourite;
  final ValueChanged<LinkWithTags> onPin;

  @override
  Widget build(BuildContext context) {
    return FocusCarousel(
      itemCount: items.length,
      imageUrlOf: (index) => linkPreviewImageUrl(items[index]),
      itemBuilder: (context, index, state) {
        final link = items[index];
        return FocusLinkCard(
          key: ValueKey('feed-link-${link.link.id}'),
          link: link,
          state: state,
          onOpen: () => onOpen(link),
          onLongPress: () => onSelect(link),
          onFavourite: () => onFavourite(link),
          onPin: () => onPin(link),
          selectionMode: selectionMode,
          selected: selectedIds.contains(link.link.id),
        );
      },
    );
  }
}
