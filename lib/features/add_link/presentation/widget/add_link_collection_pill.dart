import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/features/add_link/presentation/widget/add_link_collection_sheet.dart';
import 'package:linkvault/features/collections/presentation/widget/collection_icon_catalog.dart';
import 'package:linkvault/features/collections/repository/collections_repository.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/formatters/display_text.dart';
import 'package:linkvault/shared/presentation/widgets/frosted_pill.dart';
import 'package:linkvault/shared/presentation/widgets/network_cover_image.dart';

/// Which collection the link goes to: a frosted pill with the collection's
/// cover and name. Opens the collection picker.
class AddLinkCollectionPill extends StatelessWidget {
  const AddLinkCollectionPill({
    super.key,
    required this.collections,
    required this.selectedCollectionId,
    required this.onCollectionSelected,
  });

  final List<CollectionWithCount> collections;
  final int? selectedCollectionId;
  final ValueChanged<int?> onCollectionSelected;

  @override
  Widget build(BuildContext context) {
    final strings = linkVaultLocalizationsOf(context);
    final textTheme = Theme.of(context).textTheme;
    final secondary = LinkVaultThemeTokens.secondaryInk(context);
    final group = _selected();
    return FrostedPill(
      key: const Key('add-link-collection-selector'),
      strength: 1.25,
      padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
      onTap: () => showAddLinkCollectionSheet(
        context: context,
        collections: collections,
        selectedCollectionId: selectedCollectionId,
        onDone: onCollectionSelected,
      ),
      child: Row(
        children: [
          _cover(context, group),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              group?.collection.title.sentenceDisplayText ??
                  strings.noCollection,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.titleMedium,
            ),
          ),
          Text(
            group == null ? strings.choose : strings.change,
            style: textTheme.bodyMedium?.copyWith(color: secondary),
          ),
          Icon(Icons.chevron_right_rounded, size: 20, color: secondary),
        ],
      ),
    );
  }

  Widget _cover(BuildContext context, CollectionWithCount? group) {
    final icon = ColoredBox(
      color: LinkVaultThemeTokens.ink(context).withValues(alpha: .1),
      child: Icon(
        group == null
            ? Icons.folder_rounded
            : collectionIconForKey(group.collection.iconKey),
        size: 17,
        color: LinkVaultThemeTokens.secondaryInk(context),
      ),
    );
    final picture = group?.previewImageUrls.whereType<String>().firstOrNull;
    return ClipRRect(
      borderRadius: BorderRadius.circular(9),
      child: SizedBox.square(
        dimension: 28,
        child: picture == null
            ? icon
            : NetworkCoverImage(url: picture, fallback: icon),
      ),
    );
  }

  CollectionWithCount? _selected() {
    for (final group in collections) {
      if (group.collection.id == selectedCollectionId) return group;
    }
    return null;
  }
}
