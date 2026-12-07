import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/features/collections/presentation/widget/add_collection_save_button.dart';
import 'package:linkvault/features/collections/presentation/widget/collection_cover_editor.dart';
import 'package:linkvault/features/collections/presentation/widget/collection_icon_rail.dart';
import 'package:linkvault/features/collections/presentation/widget/collection_link_shortlist.dart';
import 'package:linkvault/features/feed/repository/link_entities.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/dominant_color_builder.dart';
import 'package:linkvault/shared/presentation/widgets/sheet_section_label.dart';
import 'package:linkvault/shared/presentation/widgets/spotlight_form_scaffold.dart';

/// New/edit collection form, "build its cover" style: the collection's own
/// card fills up as links are picked, and the sheet takes the cover's
/// colour. Icons and links are one-tap rails under it.
class AddCollectionForm extends StatelessWidget {
  const AddCollectionForm({
    super.key,
    required this.sheetMode,
    required this.isEditing,
    required this.saving,
    required this.titleController,
    required this.selectedIconKey,
    required this.selectedTag,
    required this.imageUrls,
    required this.linkCount,
    required this.onClose,
    required this.onIconSelected,
    required this.onChooseIcon,
    required this.onChooseTags,
    required this.onSave,
    this.links = const [],
    this.pickedLinkIds = const {},
    this.onToggleLink,
    this.onPickLinks,
  });

  final bool sheetMode;
  final bool isEditing;
  final bool saving;
  final TextEditingController titleController;
  final String selectedIconKey;
  final String? selectedTag;

  /// Pictures of the cover mosaic, first one largest.
  final List<String?> imageUrls;
  final int linkCount;
  final VoidCallback onClose;
  final ValueChanged<String> onIconSelected;
  final VoidCallback onChooseIcon;
  final VoidCallback onChooseTags;
  final VoidCallback? onSave;

  /// Links the new collection can start with (none when editing).
  final List<LinkWithTags> links;
  final Set<int> pickedLinkIds;
  final ValueChanged<int>? onToggleLink;

  /// Replaces the picked links with a choice made in the full list.
  final ValueChanged<List<int>>? onPickLinks;

  @override
  Widget build(BuildContext context) {
    final strings = linkVaultLocalizationsOf(context);
    final cover = imageUrls.whereType<String>().firstOrNull;
    final onToggle = onToggleLink;
    final onPick = onPickLinks;
    return DominantColorBuilder(
      url: cover,
      builder: (context, wash) => SpotlightFormScaffold(
        sheetMode: sheetMode,
        surfaceKey: const Key('add-collection-sheet-surface'),
        bottomAction: AddCollectionSaveButton(
          label: saving
              ? (isEditing ? strings.updating : strings.saving)
              : (isEditing ? strings.updateCollection : strings.addCollection),
          icon: Icons.check_rounded,
          busy: saving,
          onPressed: onSave,
        ),
        children: [
          _header(context),
          const SizedBox(height: 20),
          CollectionCoverEditor(
            titleController: titleController,
            iconKey: selectedIconKey,
            imageUrls: imageUrls,
            linkCount: linkCount,
            tag: selectedTag,
            onChooseTag: onChooseTags,
            accent: wash,
          ),
          const SizedBox(height: 24),
          SheetSectionLabel(strings.icon),
          CollectionIconRail(
            selectedIconKey: selectedIconKey,
            onSelected: onIconSelected,
            onMore: onChooseIcon,
          ),
          if (links.isNotEmpty && onToggle != null && onPick != null) ...[
            const SizedBox(height: 22),
            SheetSectionLabel(
              pickedLinkIds.isEmpty
                  ? strings.addLinksTitle
                  : '${strings.addLinksTitle} · '
                        '${strings.pickedCount(pickedLinkIds.length)}',
            ),
            CollectionLinkShortlist(
              links: links,
              pickedIds: pickedLinkIds,
              onToggle: onToggle,
              onPicked: onPick,
            ),
          ],
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    final strings = linkVaultLocalizationsOf(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            isEditing ? strings.editCollection : strings.newCollection,
            maxLines: 1,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: LinkVaultThemeTokens.ink(context),
              fontFamily: 'Oswald',
              fontSize: 28,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        if (!sheetMode)
          IconButton(
            key: const Key('add-collection-close'),
            onPressed: onClose,
            tooltip: strings.close,
            icon: const Icon(Icons.close_rounded, size: 24),
          ),
      ],
    );
  }
}
