import 'package:flutter/material.dart';

import 'package:linkvault/features/collections/presentation/widget/collection_grid_tile.dart';
import 'package:linkvault/features/collections/repository/collections_repository.dart';

/// Collections as a lazily built two-column grid, in provider order
/// (pinned first). Selection works as in the focus list: hold to start,
/// then tap to toggle.
class CollectionsGrid extends StatelessWidget {
  const CollectionsGrid({
    super.key,
    required this.items,
    required this.onOpen,
    required this.onToggleSelection,
    this.selectionMode = false,
    this.selectedIds = const <int>{},
    this.bottomPadding = 24,
  });

  final List<CollectionWithCount> items;
  final ValueChanged<CollectionWithCount> onOpen;
  final ValueChanged<CollectionWithCount> onToggleSelection;
  final bool selectionMode;
  final Set<int> selectedIds;
  final double bottomPadding;

  static const _side = 24.0;
  static const _gap = 12.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final width = (box.maxWidth - _side * 2 - _gap) / 2;
        return GridView.builder(
          key: const Key('collections-grid'),
          padding: EdgeInsets.fromLTRB(_side, 4, _side, bottomPadding),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: _gap,
            mainAxisSpacing: _gap + 4,
            mainAxisExtent: width + CollectionGridTile.captionHeight,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            return CollectionGridTile(
              key: ValueKey('collection-grid-${item.collection.id}'),
              group: item,
              selectionMode: selectionMode,
              selected: selectedIds.contains(item.collection.id),
              onTap: () =>
                  selectionMode ? onToggleSelection(item) : onOpen(item),
              onLongPress: () => onToggleSelection(item),
            );
          },
        );
      },
    );
  }
}
