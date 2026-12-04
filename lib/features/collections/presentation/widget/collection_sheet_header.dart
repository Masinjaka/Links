import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/core/database/app_database.dart';
import 'package:linkvault/features/collections/presentation/widget/collection_menu_action.dart';
import 'package:linkvault/features/collections/presentation/widget/collection_view_toggle.dart';
import 'package:linkvault/features/collections/provider/collection_view_provider.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/formatters/display_text.dart';
import 'package:linkvault/shared/presentation/widgets/compact_pill_button.dart';
import 'package:linkvault/shared/presentation/widgets/frosted_icon_button.dart';

/// Top of a collection: its name, how many links and its tag, then Add
/// links and the collection's quick actions with the board / list switch
/// at the end of their row.
/// The rest of its options are behind •••.
class CollectionSheetHeader extends StatelessWidget {
  const CollectionSheetHeader({
    super.key,
    required this.collection,
    required this.linkCount,
    required this.view,
    required this.onViewChanged,
    required this.onAddLinks,
    required this.onAction,
    required this.onOptions,
    this.onClose,
    this.showActions = true,
  });

  final Collection collection;
  final int linkCount;
  final CollectionLinksView view;
  final ValueChanged<CollectionLinksView> onViewChanged;
  final VoidCallback onAddLinks;
  final ValueChanged<CollectionMenuAction> onAction;
  final VoidCallback onOptions;

  /// Shows a close button; sheets leave it out and close by dragging.
  final VoidCallback? onClose;

  /// Add links and the quick actions; hidden while links are being picked.
  final bool showActions;

  @override
  Widget build(BuildContext context) {
    final text = linkVaultLocalizationsOf(context);
    final theme = Theme.of(context).textTheme;
    final tag = collection.tagName.trim();
    final meta = [
      text.linkCount(linkCount),
      if (tag.isNotEmpty) '#${tag.lowerDisplayText}',
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 30, 24, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  collection.title.sentenceDisplayText.toUpperCase(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.displayLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                    letterSpacing: .4,
                    height: 1.08,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              FrostedIconButton(
                key: const Key('collection-options-button'),
                icon: Icons.more_horiz_rounded,
                tooltip: text.options,
                size: 36,
                onPressed: onOptions,
              ),
              if (onClose != null) ...[
                const SizedBox(width: 8),
                FrostedIconButton(
                  key: const Key('collection-details-close'),
                  icon: Icons.close_rounded,
                  tooltip: text.close,
                  size: 36,
                  onPressed: onClose,
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Text(
            meta,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.bodySmall?.copyWith(
              fontSize: 13,
              color: LinkVaultThemeTokens.secondaryInk(context),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: showActions ? _actions(text) : const SizedBox.shrink(),
              ),
              const SizedBox(width: 10),
              CollectionViewToggle(value: view, onChanged: onViewChanged),
            ],
          ),
        ],
      ),
    );
  }

  /// Add links (just its icon when the row is tight), then favourite, pin
  /// and edit.
  Widget _actions(AppLocalizations text) {
    return Row(
      children: [
        Flexible(
          child: CompactPillButton(
            key: const Key('collection-details-add-link'),
            label: text.addLinksTitle,
            icon: Icons.add_rounded,
            collapseToIcon: true,
            onPressed: onAddLinks,
          ),
        ),
        const SizedBox(width: 10),
        FrostedIconButton(
          icon: Icons.favorite_border_rounded,
          activeIcon: Icons.favorite_rounded,
          active: collection.isFavourite,
          tooltip: collection.isFavourite
              ? text.removeFavorite
              : text.markAsFavorite,
          onPressed: () => onAction(CollectionMenuAction.favourite),
        ),
        const SizedBox(width: 10),
        FrostedIconButton(
          icon: Icons.push_pin_outlined,
          activeIcon: Icons.push_pin_rounded,
          active: collection.isPinned,
          tooltip: collection.isPinned ? text.unpin : text.pin,
          onPressed: () => onAction(CollectionMenuAction.pin),
        ),
        const SizedBox(width: 10),
        FrostedIconButton(
          icon: Icons.edit_outlined,
          tooltip: text.edit,
          onPressed: () => onAction(CollectionMenuAction.edit),
        ),
      ],
    );
  }
}
