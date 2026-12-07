import 'package:flutter/material.dart';

import 'package:linkvault/features/collections/presentation/widget/collection_link_picker_sheet.dart';
import 'package:linkvault/features/collections/presentation/widget/collection_link_shortlist_card.dart';
import 'package:linkvault/features/feed/repository/link_entities.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/widgets/frosted_pill.dart';

/// The newest links as two or three large cards to tap into a new
/// collection, and a "more" button that opens every link to search and
/// pick from.
class CollectionLinkShortlist extends StatelessWidget {
  const CollectionLinkShortlist({
    super.key,
    required this.links,
    required this.pickedIds,
    required this.onToggle,
    required this.onPicked,
  });

  final List<LinkWithTags> links;
  final Set<int> pickedIds;
  final ValueChanged<int> onToggle;

  /// The whole selection made in the full list.
  final ValueChanged<List<int>> onPicked;

  static const _gap = 12.0;
  static const _moreWidth = 44.0;
  static const _minCardWidth = 120.0;

  Future<void> _openAll(BuildContext context) async {
    // The new collection has no id yet; 0 lists every unfiled link.
    final ids = await showCollectionLinkPickerSheet(
      context: context,
      collectionId: 0,
      initialSelectedIds: pickedIds,
    );
    if (ids != null) onPicked(ids);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final room = box.maxWidth - _moreWidth - _gap;
        final columns = ((room + _gap) / (_minCardWidth + _gap)).floor().clamp(
          2,
          3,
        );
        final width = (room - _gap * (columns - 1)) / columns;
        final shown = links.take(columns).toList(growable: false);
        return Row(
          key: const Key('collection-link-shortlist'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final link in shown) ...[
              CollectionLinkShortlistCard(
                key: ValueKey('collection-shortlist-link-${link.link.id}'),
                link: link,
                width: width,
                picked: pickedIds.contains(link.link.id),
                onTap: () => onToggle(link.link.id),
              ),
              const SizedBox(width: _gap),
            ],
            if (links.length > shown.length)
              FrostedPill(
                key: const Key('collection-shortlist-more'),
                width: _moreWidth,
                height: CollectionLinkShortlistCard.thumbnailHeight(width),
                strength: 1.25,
                tooltip: linkVaultLocalizationsOf(context).allLinks,
                onTap: () => _openAll(context),
                child: const Icon(Icons.more_horiz_rounded, size: 20),
              ),
          ],
        );
      },
    );
  }
}
