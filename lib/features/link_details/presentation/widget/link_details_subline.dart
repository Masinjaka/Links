import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/features/add_link/domain/link_host.dart';
import 'package:linkvault/features/feed/repository/link_entities.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_collection_link.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_header_info.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_meta_text.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_tap_label.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_url_editor.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';

/// The line under the title: domain · collection › · reading time (or when
/// the link was saved). Tapping the domain edits the address in its place;
/// tapping the collection moves the link.
class LinkDetailsSubline extends StatefulWidget {
  const LinkDetailsSubline({super.key, required this.info});

  final LinkDetailsHeaderInfo info;

  @override
  State<LinkDetailsSubline> createState() => _LinkDetailsSublineState();
}

class _LinkDetailsSublineState extends State<LinkDetailsSubline> {
  var _editing = false;

  @override
  Widget build(BuildContext context) {
    final info = widget.info;
    final item = info.link.link;
    final style = Theme.of(context).textTheme.bodySmall?.copyWith(
      color: LinkVaultThemeTokens.secondaryInk(context),
      fontSize: 13,
      height: 18 / 13,
    );
    if (_editing) {
      return LinkDetailsUrlEditor(
        url: item.displayUrl,
        onSave: info.editor.saveUrl,
        onDone: () => setState(() => _editing = false),
        style: style?.copyWith(color: LinkVaultThemeTokens.ink(context)),
      );
    }
    final meta = linkDetailsMetaParts(
      context,
      readingTime: item.readingTime,
      addedAt: item.createdAt,
    ).first;
    final dot = Text(' · ', style: style);
    return Row(
      children: [
        Flexible(
          child: LinkDetailsTapLabel(
            key: const Key('link-details-domain'),
            label: linkVaultLocalizationsOf(context).editLinkAddress,
            onTap: () => setState(() => _editing = true),
            child: Text(
              linkHostOf(item.displayUrl),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
        ),
        dot,
        Flexible(
          child: LinkDetailsCollectionLink(
            name: info.collectionName,
            collectionId: info.collectionId,
            color: info.label,
            onSelected: info.editor.setCollection,
          ),
        ),
        dot,
        Flexible(
          child: Text(
            meta,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
      ],
    );
  }
}
