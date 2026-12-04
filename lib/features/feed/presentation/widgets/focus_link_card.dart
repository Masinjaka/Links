import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/core/text/stored_text.dart';
import 'package:linkvault/features/feed/presentation/widgets/feed_selection_checkbox.dart';
import 'package:linkvault/features/feed/presentation/widgets/link_card_display_formatters.dart';
import 'package:linkvault/features/feed/presentation/widgets/link_cover_fallback.dart';
import 'package:linkvault/features/feed/presentation/widgets/link_tag_pill.dart';
import 'package:linkvault/features/feed/repository/link_entities.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/formatters/display_text.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_card_shell.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_item_state.dart';
import 'package:linkvault/shared/presentation/widgets/network_cover_image.dart';
import 'package:linkvault/shared/presentation/widgets/overlay_circle_button.dart';

/// A bookmark rendered as a focus-list card: a pill with its title when
/// collapsed, a picture-led card with summary and tags when focused.
class FocusLinkCard extends StatelessWidget {
  const FocusLinkCard({
    super.key,
    required this.link,
    required this.state,
    required this.onOpen,
    this.onLongPress,
    this.onFavourite,
    this.onPin,
    this.selectionMode = false,
    this.selected = false,
  });

  final LinkWithTags link;
  final FocusItemState state;
  final VoidCallback onOpen;
  final VoidCallback? onLongPress;
  final VoidCallback? onFavourite;
  final VoidCallback? onPin;
  final bool selectionMode;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final item = link.link;
    final text = linkVaultLocalizationsOf(context);
    return FocusCardShell(
      state: state,
      title: item.title.cleanLine.sentenceDisplayText,
      selected: selected,
      openWhenCollapsed: selectionMode,
      onOpen: onOpen,
      onLongPress: onLongPress,
      leading: selectionMode ? FeedSelectionCheckbox(selected: selected) : null,
      media: Stack(
        fit: StackFit.expand,
        children: [
          NetworkCoverImage(
            url: linkPreviewImageUrl(link),
            fallback: LinkCoverFallback(
              domain: item.domain,
              iconUrl: item.faviconUrl,
            ),
          ),
          if (item.contentType == 'video')
            const Center(
              child: Icon(
                Icons.play_circle_fill_rounded,
                size: 54,
                color: Colors.white,
                shadows: [Shadow(blurRadius: 12)],
              ),
            ),
        ],
      ),
      actions: selectionMode
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                OverlayCircleButton(
                  icon: item.isPinned
                      ? Icons.push_pin_rounded
                      : Icons.push_pin_outlined,
                  tooltip: item.isPinned ? text.unpin : text.pin,
                  onPressed: onPin,
                ),
                const SizedBox(width: 8),
                OverlayCircleButton(
                  icon: item.isFavourite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  tooltip: text.favoriteLinkTooltip,
                  onPressed: onFavourite,
                ),
              ],
            ),
      details: _details(context),
    );
  }

  Widget _details(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final secondary = LinkVaultThemeTokens.secondaryInk(context);
    final description = link.link.description.cleanParagraph;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          compactLinkUrl(link.link.url),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.labelMedium?.copyWith(color: secondary),
        ),
        if (description.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            description,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall?.copyWith(color: secondary, height: 1.3),
          ),
        ],
        if (link.tags.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final tag in link.tags.take(3)) LinkTagPill(label: tag.name),
            ],
          ),
        ],
      ],
    );
  }
}
