import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/features/collections/presentation/widget/collection_mosaic.dart';
import 'package:linkvault/features/collections/presentation/widget/collection_name_field.dart';
import 'package:linkvault/features/collections/presentation/widget/collection_tag_pill.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';

/// The collection's card as the list shows it (cover mosaic, or its icon
/// while it has no pictures, then link count and tag), with the name typed
/// straight onto it. Tinted with the cover's [accent] like a focused card.
class CollectionCoverEditor extends StatelessWidget {
  const CollectionCoverEditor({
    super.key,
    required this.titleController,
    required this.iconKey,
    required this.imageUrls,
    required this.linkCount,
    required this.tag,
    required this.onChooseTag,
    this.accent,
  });

  final TextEditingController titleController;
  final String iconKey;
  final List<String?> imageUrls;
  final int linkCount;
  final String? tag;
  final VoidCallback onChooseTag;
  final Color? accent;

  static const coverHeight = 180.0;

  @override
  Widget build(BuildContext context) {
    final glass = LinkVaultThemeTokens.ink(context).withValues(alpha: .08);
    final tint =
        accent?.withValues(alpha: .2) ??
        LinkVaultThemeTokens.primary(context).withValues(alpha: .07);
    return AnimatedContainer(
      key: const Key('collection-cover-editor'),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOut,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Color.alphaBlend(tint, glass),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              height: coverHeight,
              width: double.infinity,
              child: CollectionMosaic(iconKey: iconKey, imageUrls: imageUrls),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 16, 10, 8),
            child: Column(
              children: [
                CollectionNameField(controller: titleController),
                const SizedBox(height: 6),
                Text(
                  linkVaultLocalizationsOf(context).linkCount(linkCount),
                  key: const Key('collection-cover-link-count'),
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: LinkVaultThemeTokens.secondaryInk(context),
                  ),
                ),
                const SizedBox(height: 10),
                CollectionTagPill(tag: tag, onTap: onChooseTag),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
