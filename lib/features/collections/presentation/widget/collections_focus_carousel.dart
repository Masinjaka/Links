import 'package:flutter/material.dart';

import 'package:linkvault/features/collections/presentation/widget/focus_collection_card.dart';
import 'package:linkvault/features/collections/repository/collections_repository.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_carousel.dart';

/// Collections as a focus carousel; pinned collections come first
/// (provider order).
class CollectionsFocusCarousel extends StatelessWidget {
  const CollectionsFocusCarousel({
    super.key,
    required this.items,
    required this.onOpen,
    required this.onToggleSelection,
    this.selectionMode = false,
    this.selectedIds = const <int>{},
  });

  final List<CollectionWithCount> items;
  final ValueChanged<CollectionWithCount> onOpen;
  final ValueChanged<CollectionWithCount> onToggleSelection;
  final bool selectionMode;
  final Set<int> selectedIds;

  @override
  Widget build(BuildContext context) {
    return FocusCarousel(
      itemCount: items.length,
      imageUrlOf: (index) => items[index].previewImageUrls.firstOrNull,
      itemBuilder: (context, index, state) {
        final item = items[index];
        return FocusCollectionCard(
          key: ValueKey('collection-${item.collection.id}'),
          group: item,
          state: state,
          onOpen: () => selectionMode ? onToggleSelection(item) : onOpen(item),
          onLongPress: selectionMode ? null : () => onToggleSelection(item),
          selectionMode: selectionMode,
          selected: selectedIds.contains(item.collection.id),
        );
      },
    );
  }
}
