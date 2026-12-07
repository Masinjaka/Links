import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:linkvault/features/add_link/presentation/widget/add_link_collection_sheet.dart';
import 'package:linkvault/features/collections/provider/collections_providers.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_tap_label.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';

/// The link's collection with a chevron ("Fitness ›") in the sheet's label
/// colour; tapping it opens the collection picker to move the link. With
/// no collection it reads "No collection", fainter.
class LinkDetailsCollectionLink extends ConsumerWidget {
  const LinkDetailsCollectionLink({
    super.key,
    required this.name,
    required this.collectionId,
    required this.color,
    required this.onSelected,
    this.fontSize = 13,
    this.padding = const EdgeInsets.symmetric(vertical: 2),
  });

  final String? name;
  final int? collectionId;
  final Color color;
  final ValueChanged<int?> onSelected;
  final double fontSize;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = linkVaultLocalizationsOf(context);
    final collection = name?.trim() ?? '';
    final tint = collection.isEmpty ? color.withValues(alpha: .6) : color;
    return LinkDetailsTapLabel(
      key: const Key('link-details-collection'),
      label: text.collection,
      padding: padding,
      onTap: () => showAddLinkCollectionSheet(
        context: context,
        collections: ref.read(collectionsProvider).value ?? const [],
        selectedCollectionId: collectionId,
        onDone: onSelected,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              collection.isEmpty ? text.noCollection : collection,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: tint,
                fontSize: fontSize,
                fontWeight: FontWeight.w600,
                height: 18 / fontSize,
              ),
            ),
          ),
          Icon(Icons.chevron_right_rounded, size: 14, color: tint),
        ],
      ),
    );
  }
}
