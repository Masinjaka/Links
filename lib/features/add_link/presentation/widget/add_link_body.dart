import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:linkvault/features/add_link/domain/normalized_url.dart';
import 'package:linkvault/features/add_link/presentation/widget/add_link_collection_pill.dart';
import 'package:linkvault/features/add_link/presentation/widget/add_link_extras.dart';
import 'package:linkvault/features/add_link/presentation/widget/add_link_paste_card.dart';
import 'package:linkvault/features/add_link/presentation/widget/add_link_save_button.dart';
import 'package:linkvault/features/add_link/presentation/widget/add_link_spotlight_card.dart';
import 'package:linkvault/features/add_link/presentation/widget/add_link_url_area.dart';
import 'package:linkvault/features/add_link/presentation/widget/add_link_widgets.dart';
import 'package:linkvault/features/add_link/repository/add_link_metadata_repository.dart';
import 'package:linkvault/features/collections/repository/collections_repository.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/dominant_color_builder.dart';
import 'package:linkvault/shared/presentation/widgets/spotlight_form_scaffold.dart';

/// New/edit link form, "spotlight" style: the link becomes the list's own
/// card as soon as it is pasted, and the sheet takes its picture's colour.
/// Collection, tags and note follow as small frosted pills.
class AddLinkBody extends StatelessWidget {
  const AddLinkBody({
    super.key,
    required this.isEditing,
    required this.isSaving,
    required this.urlController,
    required this.tagController,
    required this.noteController,
    required this.urlDraft,
    this.urlError,
    required this.preview,
    required this.availableTags,
    required this.selectedTags,
    required this.collections,
    required this.selectedCollectionId,
    this.sheetMode = false,
    required this.onBack,
    required this.onUrlChanged,
    required this.onAddTag,
    required this.onToggleTag,
    required this.onCollectionSelected,
    required this.onSave,
  });

  final bool isEditing;
  final bool isSaving;
  final TextEditingController urlController;
  final TextEditingController tagController;
  final TextEditingController noteController;
  final String urlDraft;
  final String? urlError;
  final AsyncValue<AddLinkMetadata?> preview;
  final List<String> availableTags;
  final Set<String> selectedTags;
  final List<CollectionWithCount> collections;
  final int? selectedCollectionId;
  final bool sheetMode;
  final VoidCallback onBack;
  final ValueChanged<String> onUrlChanged;
  final ValueChanged<String> onAddTag;
  final ValueChanged<String> onToggleTag;
  final ValueChanged<int?> onCollectionSelected;
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    // Only a real link gets a card; anything else would never load.
    final hasUrl = bookmarkUrlError(urlDraft) == null;
    final metadata = hasUrl ? preview.asData?.value : null;
    return DominantColorBuilder(
      url: metadata?.imageUrl,
      builder: (context, wash) => SpotlightFormScaffold(
        sheetMode: sheetMode,
        surfaceKey: const Key('add-link-sheet-surface'),
        wash: hasUrl ? wash : null,
        bottomAction: _saveButton(context, hasUrl),
        children: [
          AddLinkPageHeader(
            onBack: sheetMode ? null : onBack,
            title: isEditing
                ? linkVaultLocalizationsOf(context).editLink
                : linkVaultLocalizationsOf(context).newLink,
          ),
          const SizedBox(height: 20),
          AddLinkUrlArea(
            controller: urlController,
            onChanged: onUrlChanged,
            resolved: hasUrl,
            errorText: urlError,
            iconUrl: metadata?.siteIconUrl,
            accent: wash,
          ),
          const SizedBox(height: 14),
          if (!hasUrl)
            AddLinkPasteCard(
              onPasted: (url) {
                urlController.text = url;
                onUrlChanged(url);
              },
            )
          else ...[
            AddLinkSpotlightCard(
              preview: preview,
              rawUrl: urlDraft,
              accent: wash,
            ),
            const SizedBox(height: 12),
            AddLinkCollectionPill(
              collections: collections,
              selectedCollectionId: selectedCollectionId,
              onCollectionSelected: onCollectionSelected,
            ),
            const SizedBox(height: 8),
            AddLinkExtras(
              availableTags: availableTags,
              selectedTags: selectedTags,
              tagController: tagController,
              onAddTag: onAddTag,
              onToggleTag: onToggleTag,
              noteController: noteController,
            ),
          ],
        ],
      ),
    );
  }

  Widget _saveButton(BuildContext context, bool hasUrl) {
    final strings = linkVaultLocalizationsOf(context);
    return AddLinkSaveButton(
      label: isSaving
          ? (isEditing ? strings.updating : strings.saving)
          : (isEditing ? strings.updateLink : strings.addLink),
      icon: hasUrl ? Icons.check_rounded : null,
      busy: isSaving,
      // Something has to be typed first; a wrong address is explained
      // under the field when saving.
      onPressed: urlDraft.trim().isEmpty ? null : onSave,
    );
  }
}
