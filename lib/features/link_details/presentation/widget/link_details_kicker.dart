import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:linkvault/features/add_link/domain/link_host.dart';
import 'package:linkvault/features/add_link/presentation/widget/add_link_collection_sheet.dart';
import 'package:linkvault/features/collections/provider/collections_providers.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/widgets/inline_edit_field.dart';

/// The line above the headline, like a magazine's section label: the
/// site's icon and domain, then the link's collection. Tapping the domain
/// edits the address in place; tapping the collection moves the link.
class LinkDetailsKicker extends ConsumerStatefulWidget {
  const LinkDetailsKicker({
    super.key,
    required this.url,
    required this.color,
    required this.onSaveUrl,
    required this.onCollectionSelected,
    this.iconUrl,
    this.collectionName,
    this.collectionId,
  });

  final String url;
  final Color color;
  final String? iconUrl;
  final String? collectionName;
  final int? collectionId;
  final Future<void> Function(String url) onSaveUrl;
  final ValueChanged<int?> onCollectionSelected;

  @override
  ConsumerState<LinkDetailsKicker> createState() => _LinkDetailsKickerState();
}

class _LinkDetailsKickerState extends ConsumerState<LinkDetailsKicker> {
  var _editing = false;

  void _pickCollection() {
    showAddLinkCollectionSheet(
      context: context,
      collections: ref.read(collectionsProvider).value ?? const [],
      selectedCollectionId: widget.collectionId,
      onDone: widget.onCollectionSelected,
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = linkVaultLocalizationsOf(context);
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
      color: widget.color,
      fontSize: 12,
      fontWeight: FontWeight.w800,
      letterSpacing: .8,
      height: 1.2,
    );
    if (_editing) {
      return InlineEditField(
        fieldKey: const Key('link-details-url-field'),
        value: widget.url,
        semanticLabel: text.linkUrlLabel,
        onSave: widget.onSaveUrl,
        autofocus: true,
        maxLines: 2,
        keyboardType: TextInputType.url,
        onDone: () => setState(() => _editing = false),
        style: style?.copyWith(letterSpacing: .2, fontSize: 13),
      );
    }
    final collection = widget.collectionName?.trim() ?? '';
    return Row(
      children: [
        _icon(),
        const SizedBox(width: 8),
        Flexible(
          child: _tap(
            key: const Key('link-details-domain'),
            label: text.editLinkAddress,
            onTap: () => setState(() => _editing = true),
            child: Text(
              linkHostOf(widget.url).toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
        ),
        Text(
          '  ·  ',
          style: style?.copyWith(color: widget.color.withValues(alpha: .5)),
        ),
        Flexible(
          child: _tap(
            key: const Key('link-details-collection'),
            label: text.collection,
            onTap: _pickCollection,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    (collection.isEmpty ? text.noCollection : collection)
                        .toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: collection.isEmpty
                        ? style?.copyWith(
                            color: widget.color.withValues(alpha: .6),
                          )
                        : style,
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 16,
                  color: widget.color,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _tap({
    required Key key,
    required String label,
    required VoidCallback onTap,
    required Widget child,
  }) {
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        key: key,
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: child,
        ),
      ),
    );
  }

  Widget _icon() {
    final fill = DecoratedBox(
      decoration: BoxDecoration(
        color: widget.color.withValues(alpha: .35),
        borderRadius: BorderRadius.circular(5),
      ),
    );
    final icon = widget.iconUrl?.trim() ?? '';
    return ClipRRect(
      borderRadius: BorderRadius.circular(5),
      child: SizedBox.square(
        dimension: 16,
        child: icon.isEmpty
            ? fill
            : CachedNetworkImage(
                imageUrl: icon,
                memCacheWidth: 48,
                fit: BoxFit.cover,
                placeholder: (_, _) => fill,
                errorWidget: (_, _, _) => fill,
              ),
      ),
    );
  }
}
