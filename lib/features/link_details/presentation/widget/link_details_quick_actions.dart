import 'package:flutter/material.dart';

import 'package:linkvault/core/database/app_database.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_menu_action.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/widgets/frosted_icon_button.dart';

/// Favourite, pin, share and archive, one tap each, under the headline;
/// the rest of the link's options sit behind ••• at the end of the row.
class LinkDetailsQuickActions extends StatelessWidget {
  const LinkDetailsQuickActions({
    super.key,
    required this.link,
    required this.onSelected,
    required this.onOptions,
  });

  final Link link;
  final ValueChanged<LinkMenuAction> onSelected;
  final VoidCallback onOptions;

  @override
  Widget build(BuildContext context) {
    final text = linkVaultLocalizationsOf(context);
    Widget action(
      LinkMenuAction action,
      IconData icon,
      String tooltip, {
      IconData? activeIcon,
      bool active = false,
    }) => Padding(
      padding: const EdgeInsets.only(right: 10),
      child: FrostedIconButton(
        key: ValueKey('link-details-action-${action.name}'),
        icon: icon,
        activeIcon: activeIcon,
        active: active,
        tooltip: tooltip,
        onPressed: () => onSelected(action),
      ),
    );
    return Row(
      children: [
        action(
          LinkMenuAction.favourite,
          Icons.favorite_border_rounded,
          link.isFavourite ? text.removeFavorite : text.markAsFavorite,
          activeIcon: Icons.favorite_rounded,
          active: link.isFavourite,
        ),
        action(
          LinkMenuAction.pin,
          Icons.push_pin_outlined,
          link.isPinned ? text.unpin : text.pin,
          activeIcon: Icons.push_pin_rounded,
          active: link.isPinned,
        ),
        action(LinkMenuAction.share, Icons.ios_share_rounded, text.share),
        action(LinkMenuAction.archive, Icons.archive_outlined, text.archive),
        const Spacer(),
        FrostedIconButton(
          key: const Key('link-options-button'),
          icon: Icons.more_horiz_rounded,
          tooltip: text.linkOptions,
          onPressed: onOptions,
        ),
      ],
    );
  }
}
