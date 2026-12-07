import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:linkvault/features/feed/presentation/widgets/feed_selection_checkbox.dart';
import 'package:linkvault/features/feed/presentation/widgets/kinetic_link_card.dart';
import 'package:linkvault/features/feed/provider/feed_providers.dart';
import 'package:linkvault/features/feed/repository/link_entities.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';

/// The link picker's cards; a tap checks or unchecks a link.
class CollectionLinkPickerList extends ConsumerWidget {
  const CollectionLinkPickerList({
    super.key,
    required this.links,
    required this.selectedIds,
    required this.onToggle,
  });

  final List<LinkWithTags> links;
  final Set<int> selectedIds;
  final ValueChanged<int> onToggle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (links.isEmpty) {
      return Center(
        child: Text(linkVaultLocalizationsOf(context).noAvailableLinks),
      );
    }
    final feed = ref.read(feedRepositoryProvider);
    return ListView.separated(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: links.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = links[index];
        final link = item.link;
        return KeyedSubtree(
          key: ValueKey('collection-link-choice-${link.id}'),
          child: KineticLinkCard(
            link: item,
            leading: selectedIds.contains(link.id)
                ? const FeedSelectionCheckbox(selected: true)
                : null,
            onOpen: () => onToggle(link.id),
            onFavourite: () => feed.setFavourite([link.id], !link.isFavourite),
            onPin: () => feed.setPinned([link.id], !link.isPinned),
          ),
        );
      },
    );
  }
}
