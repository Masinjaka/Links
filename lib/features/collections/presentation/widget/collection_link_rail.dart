import 'package:flutter/material.dart';

import 'package:linkvault/features/collections/presentation/widget/collection_link_rail_tile.dart';
import 'package:linkvault/features/feed/repository/link_entities.dart';

/// A scrolling row of link covers to tap into a new collection. Built
/// lazily, so a long library costs only the covers on screen.
class CollectionLinkRail extends StatelessWidget {
  const CollectionLinkRail({
    super.key,
    required this.links,
    required this.pickedIds,
    required this.onToggle,
  });

  final List<LinkWithTags> links;
  final Set<int> pickedIds;
  final ValueChanged<int> onToggle;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: CollectionLinkRailTile.size + 30,
      child: ListView.separated(
        key: const Key('collection-link-rail'),
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        // Room for the check badges above the covers.
        padding: const EdgeInsets.only(top: 6, right: 6),
        itemCount: links.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final link = links[index];
          final id = link.link.id;
          return CollectionLinkRailTile(
            key: ValueKey('collection-rail-link-$id'),
            link: link,
            picked: pickedIds.contains(id),
            onTap: () => onToggle(id),
          );
        },
      ),
    );
  }
}
