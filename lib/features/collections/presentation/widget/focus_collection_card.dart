import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/features/collections/presentation/widget/collection_mosaic.dart';
import 'package:linkvault/features/collections/repository/collections_repository.dart';
import 'package:linkvault/features/feed/presentation/widgets/feed_selection_checkbox.dart';
import 'package:linkvault/features/feed/presentation/widgets/link_tag_pill.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/formatters/display_text.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_card_shell.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_item_state.dart';

/// A collection rendered as a focus-list card: title pill when collapsed,
/// cover mosaic with link count and tag when focused.
class FocusCollectionCard extends StatelessWidget {
  const FocusCollectionCard({
    super.key,
    required this.group,
    required this.state,
    required this.onOpen,
    this.onLongPress,
    this.selectionMode = false,
    this.selected = false,
  });

  final CollectionWithCount group;
  final FocusItemState state;
  final VoidCallback onOpen;
  final VoidCallback? onLongPress;
  final bool selectionMode;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final collection = group.collection;
    final text = linkVaultLocalizationsOf(context);
    final tag = collection.tagName.trim();
    return FocusCardShell(
      state: state,
      title: collection.title.sentenceDisplayText,
      selected: selected,
      openWhenCollapsed: selectionMode,
      onOpen: onOpen,
      onLongPress: onLongPress,
      leading: selectionMode ? FeedSelectionCheckbox(selected: selected) : null,
      media: CollectionMosaic(
        iconKey: collection.iconKey,
        imageUrls: group.previewImageUrls,
      ),
      details: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text.linkCount(group.count),
            key: const Key('collection-card-link-count'),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: LinkVaultThemeTokens.secondaryInk(context),
            ),
          ),
          const SizedBox(height: 10),
          LinkTagPill(label: tag.isEmpty ? text.general : tag),
        ],
      ),
    );
  }
}
