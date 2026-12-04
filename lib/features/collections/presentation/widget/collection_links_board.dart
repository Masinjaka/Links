import 'package:flutter/material.dart';

import 'package:linkvault/features/collections/presentation/widget/collection_board_tile.dart';
import 'package:linkvault/features/feed/presentation/widgets/link_card_display_formatters.dart';
import 'package:linkvault/features/feed/repository/link_entities.dart';

/// A collection's links as a two-column board. Each link goes to the
/// shorter column, so the columns stay level; both build lazily, side by
/// side in one scroll view. Saved pictures don't record their size, so
/// picture heights follow a steady pattern per link.
class CollectionLinksBoard extends StatelessWidget {
  const CollectionLinksBoard({
    super.key,
    required this.links,
    required this.onOpen,
    required this.onSelect,
    this.selectionMode = false,
    this.selectedIds = const {},
    this.bottomPadding = 24,
  });

  final List<LinkWithTags> links;
  final ValueChanged<LinkWithTags> onOpen;
  final ValueChanged<LinkWithTags> onSelect;
  final bool selectionMode;
  final Set<int> selectedIds;
  final double bottomPadding;

  static const _side = 24.0;
  static const _gap = 12.0;

  /// Picture height as a share of the column width, cycled by link id.
  static const _pictureRatios = [.78, .62, .9, .7];
  static const _bandRatio = .62;

  static double pictureHeightOf(LinkWithTags link, double width) {
    final picture = linkPreviewImageUrl(link)?.trim() ?? '';
    if (picture.isEmpty) return width * _bandRatio;
    return width * _pictureRatios[link.link.id % _pictureRatios.length];
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final width = (box.maxWidth - _side * 2 - _gap) / 2;
        final columns = _columns(width);
        return CustomScrollView(
          key: const Key('collection-links-board'),
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(_side, 4, _side, bottomPadding),
              sliver: SliverCrossAxisGroup(
                slivers: [
                  SliverCrossAxisExpanded(
                    flex: 1,
                    sliver: _column(columns.$1, width),
                  ),
                  const SliverConstrainedCrossAxis(
                    maxExtent: _gap,
                    sliver: SliverToBoxAdapter(child: SizedBox.shrink()),
                  ),
                  SliverCrossAxisExpanded(
                    flex: 1,
                    sliver: _column(columns.$2, width),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  (List<LinkWithTags>, List<LinkWithTags>) _columns(double width) {
    final left = <LinkWithTags>[], right = <LinkWithTags>[];
    var leftHeight = 0.0, rightHeight = 0.0;
    // Roughly how many characters fit on one 14px headline line.
    final perLine = (width / 7.6).floor().clamp(8, 60);
    for (final link in links) {
      final lines = link.link.title.length > perLine ? 2 : 1;
      final height = pictureHeightOf(link, width) + lines * 17.5 + 25 + _gap;
      if (leftHeight <= rightHeight) {
        left.add(link);
        leftHeight += height;
      } else {
        right.add(link);
        rightHeight += height;
      }
    }
    return (left, right);
  }

  Widget _column(List<LinkWithTags> items, double width) {
    return SliverList.builder(
      itemCount: items.length,
      itemBuilder: (context, index) {
        final link = items[index];
        return Padding(
          key: ValueKey('collection-detail-link-${link.link.id}'),
          padding: const EdgeInsets.only(bottom: _gap),
          child: CollectionBoardTile(
            link: link,
            pictureHeight: pictureHeightOf(link, width),
            selectionMode: selectionMode,
            selected: selectedIds.contains(link.link.id),
            onTap: () => selectionMode ? onSelect(link) : onOpen(link),
            onLongPress: () => onSelect(link),
          ),
        );
      },
    );
  }
}
