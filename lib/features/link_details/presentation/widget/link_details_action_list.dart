import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_action_row.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_header_info.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_menu_action.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';

/// The link's actions as a short labelled list on a frosted card, for the
/// column beside an upright video: Open link (in the accent), favourite,
/// pin, share, archive, then the rest of the options.
class LinkDetailsActionList extends StatelessWidget {
  const LinkDetailsActionList({super.key, required this.info});

  final LinkDetailsHeaderInfo info;

  @override
  Widget build(BuildContext context) {
    final text = linkVaultLocalizationsOf(context);
    final item = info.link.link;
    return Material(
      color: LinkVaultThemeTokens.ink(context).withValues(alpha: .06),
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LinkDetailsActionRow(
              key: const Key('link-details-open'),
              icon: Icons.open_in_new_rounded,
              label: text.openLink,
              accent: true,
              onPressed: info.onOpen,
            ),
            LinkDetailsActionRow(
              key: const ValueKey('link-details-action-favourite'),
              icon: item.isFavourite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              label: text.favorite,
              active: item.isFavourite,
              onPressed: () => info.onAction(LinkMenuAction.favourite),
            ),
            LinkDetailsActionRow(
              key: const ValueKey('link-details-action-pin'),
              icon: item.isPinned
                  ? Icons.push_pin_rounded
                  : Icons.push_pin_outlined,
              label: item.isPinned ? text.unpin : text.pin,
              active: item.isPinned,
              onPressed: () => info.onAction(LinkMenuAction.pin),
            ),
            LinkDetailsActionRow(
              key: const ValueKey('link-details-action-share'),
              icon: Icons.ios_share_rounded,
              label: text.share,
              onPressed: () => info.onAction(LinkMenuAction.share),
            ),
            LinkDetailsActionRow(
              key: const ValueKey('link-details-action-archive'),
              icon: Icons.archive_outlined,
              label: text.archive,
              onPressed: () => info.onAction(LinkMenuAction.archive),
            ),
            LinkDetailsActionRow(
              key: const Key('link-options-button'),
              icon: Icons.more_horiz_rounded,
              label: text.options,
              muted: true,
              onPressed: info.onOptions,
            ),
          ],
        ),
      ),
    );
  }
}
