import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/features/add_link/presentation/widget/add_link_collection_sheet.dart';
import 'package:linkvault/features/collections/provider/collections_providers.dart';
import 'package:linkvault/features/collections/repository/collections_repository.dart';
import 'package:linkvault/shared/presentation/formatters/display_text.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';

/// The link's collection; tapping opens the collection picker so the link
/// can be moved without leaving the details sheet.
class LinkDetailsCollectionPill extends ConsumerWidget {
  const LinkDetailsCollectionPill({
    super.key,
    this.collectionName,
    this.collectionId,
    this.onSelected,
  });

  final String? collectionName;
  final int? collectionId;
  final ValueChanged<int?>? onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = linkVaultLocalizationsOf(context);
    final secondary = LinkVaultThemeTokens.secondaryInk(context);
    final select = onSelected;
    final collections = select == null
        ? const <CollectionWithCount>[]
        : ref.watch(collectionsProvider).value ?? const [];
    return Material(
      color: LinkVaultThemeTokens.surface(context),
      borderRadius: BorderRadius.circular(27),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const Key('link-details-collection'),
        onTap: select == null
            ? null
            : () => showAddLinkCollectionSheet(
                context: context,
                collections: collections,
                selectedCollectionId: collectionId,
                onDone: select,
              ),
        child: SizedBox(
          height: 54,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text(
                  text.collection,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    collectionName?.sentenceDisplayText ?? text.noCollection,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: secondary,
                      fontSize: 12,
                    ),
                  ),
                ),
                if (select != null) ...[
                  const SizedBox(width: 4),
                  Icon(Icons.chevron_right_rounded, size: 20, color: secondary),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
