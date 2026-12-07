import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/core/text/stored_text.dart';
import 'package:linkvault/features/add_link/domain/link_host.dart';
import 'package:linkvault/features/feed/repository/link_entities.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_action_list.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_collection_link.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_favicon.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_header_info.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_meta_text.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_tap_label.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_title_field.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_url_editor.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';

/// The column beside an upright video: site, title (up to four lines),
/// collection and age at the top, and the action list at the bottom, level
/// with the video's bottom edge when the parent asks for the video's height
/// as a minimum. Tapping the site edits the address in its place.
class LinkDetailsReelColumn extends StatefulWidget {
  const LinkDetailsReelColumn({super.key, required this.info});

  final LinkDetailsHeaderInfo info;

  @override
  State<LinkDetailsReelColumn> createState() => _LinkDetailsReelColumnState();
}

class _LinkDetailsReelColumnState extends State<LinkDetailsReelColumn> {
  var _editing = false;

  @override
  Widget build(BuildContext context) {
    final info = widget.info;
    final item = info.link.link;
    final textTheme = Theme.of(context).textTheme;
    final site = textTheme.labelMedium?.copyWith(
      color: info.label,
      fontSize: 12,
      fontWeight: FontWeight.w600,
      height: 18 / 12,
    );
    final meta = linkDetailsMetaParts(
      context,
      readingTime: item.readingTime,
      addedAt: item.createdAt,
    ).join(' · ');
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_editing)
              LinkDetailsUrlEditor(
                url: item.displayUrl,
                onSave: info.editor.saveUrl,
                onDone: () => setState(() => _editing = false),
                maxLines: 3,
                style: site?.copyWith(color: LinkVaultThemeTokens.ink(context)),
              )
            else
              LinkDetailsTapLabel(
                key: const Key('link-details-domain'),
                label: linkVaultLocalizationsOf(context).editLinkAddress,
                padding: const EdgeInsets.only(bottom: 2),
                onTap: () => setState(() => _editing = true),
                child: Row(
                  spacing: 6,
                  children: [
                    LinkDetailsFavicon(url: item.faviconUrl, color: info.label),
                    Flexible(
                      child: Text(
                        linkHostOf(item.displayUrl),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: site,
                      ),
                    ),
                  ],
                ),
              ),
            LinkDetailsTitleField(
              title: item.title.cleanLine,
              onSave: info.editor.saveTitle,
              fontSize: 16,
              maxLines: 4,
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: LinkDetailsCollectionLink(
                name: info.collectionName,
                collectionId: info.collectionId,
                color: info.label,
                onSelected: info.editor.setCollection,
                fontSize: 12,
              ),
            ),
            Text(
              meta,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodySmall?.copyWith(
                color: LinkVaultThemeTokens.secondaryInk(context),
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
        LinkDetailsActionList(info: info),
      ],
    );
  }
}
