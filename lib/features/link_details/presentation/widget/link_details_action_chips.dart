import 'package:flutter/material.dart';

import 'package:linkvault/features/link_details/presentation/widget/link_details_action_chip.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_header_info.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_menu_action.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';

/// The actions under the title, in one row that scrolls sideways and runs
/// to the sheet's edges: Open link first, in the accent, then pin, share,
/// archive and ••• for the rest of the options. The favourite is the heart
/// beside the title.
class LinkDetailsActionChips extends StatelessWidget {
  const LinkDetailsActionChips({super.key, required this.info});

  final LinkDetailsHeaderInfo info;

  @override
  Widget build(BuildContext context) {
    final text = linkVaultLocalizationsOf(context);
    final pinned = info.link.link.isPinned;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        spacing: 8,
        children: [
          LinkDetailsActionChip(
            key: const Key('link-details-open'),
            icon: Icons.open_in_new_rounded,
            label: text.openLink,
            tooltip: text.openLink,
            primary: true,
            onPressed: info.onOpen,
          ),
          LinkDetailsActionChip(
            key: const ValueKey('link-details-action-pin'),
            icon: pinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
            label: pinned ? text.unpin : text.pin,
            tooltip: pinned ? text.unpin : text.pin,
            active: pinned,
            onPressed: () => info.onAction(LinkMenuAction.pin),
          ),
          LinkDetailsActionChip(
            key: const ValueKey('link-details-action-share'),
            icon: Icons.ios_share_rounded,
            label: text.share,
            tooltip: text.share,
            onPressed: () => info.onAction(LinkMenuAction.share),
          ),
          LinkDetailsActionChip(
            key: const ValueKey('link-details-action-archive'),
            icon: Icons.archive_outlined,
            label: text.archive,
            tooltip: text.archive,
            onPressed: () => info.onAction(LinkMenuAction.archive),
          ),
          LinkDetailsActionChip(
            key: const Key('link-options-button'),
            icon: Icons.more_horiz_rounded,
            tooltip: text.linkOptions,
            onPressed: info.onOptions,
          ),
        ],
      ),
    );
  }
}
