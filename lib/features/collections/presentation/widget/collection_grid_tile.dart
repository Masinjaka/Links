import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/features/collections/presentation/widget/collection_mosaic.dart';
import 'package:linkvault/features/collections/repository/collections_repository.dart';
import 'package:linkvault/features/feed/presentation/widgets/feed_selection_checkbox.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/formatters/display_text.dart';

/// One collection in the Collections grid: a square cover mosaic, then
/// its name and link count, styled like a tile of the links board.
class CollectionGridTile extends StatelessWidget {
  const CollectionGridTile({
    super.key,
    required this.group,
    required this.onTap,
    required this.onLongPress,
    this.selectionMode = false,
    this.selected = false,
  });

  final CollectionWithCount group;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final bool selectionMode;
  final bool selected;

  static const _radius = 16.0;

  /// Height under the square cover: the gap, one name line and the count.
  static const captionHeight = 7.0 + 18 + 2 + 16;

  @override
  Widget build(BuildContext context) {
    final collection = group.collection;
    final textTheme = Theme.of(context).textTheme;
    final accent = LinkVaultThemeTokens.primary(context);
    return Semantics(
      button: true,
      selected: selectionMode && selected,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(_radius),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: Container(
                foregroundDecoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(_radius),
                  border: selectionMode && selected
                      ? Border.all(color: accent, width: 3)
                      : null,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(_radius),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ColoredBox(
                        color: LinkVaultThemeTokens.surface(context),
                        child: CollectionMosaic(
                          iconKey: collection.iconKey,
                          imageUrls: group.previewImageUrls,
                        ),
                      ),
                      if (selectionMode)
                        Positioned(
                          top: 8,
                          left: 8,
                          child: FeedSelectionCheckbox(selected: selected),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 7),
            Text(
              collection.title.sentenceDisplayText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.titleSmall?.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                height: 1.25,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              linkVaultLocalizationsOf(context).linkCount(group.count),
              maxLines: 1,
              style: textTheme.bodySmall?.copyWith(
                fontSize: 12,
                height: 1.3,
                color: LinkVaultThemeTokens.secondaryInk(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
