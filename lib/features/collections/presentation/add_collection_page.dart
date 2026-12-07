import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:linkvault/core/database/app_database.dart';
import 'package:linkvault/features/add_link/domain/tag_name_normalizer.dart';
import 'package:linkvault/features/add_link/presentation/widget/add_link_tags_sheet.dart';
import 'package:linkvault/features/collections/application/collection_draft_saver.dart';
import 'package:linkvault/features/collections/domain/suggested_collection_tags.dart';
import 'package:linkvault/features/collections/presentation/widget/add_collection_form.dart';
import 'package:linkvault/features/collections/presentation/widget/collection_icon_picker_sheet.dart';
import 'package:linkvault/features/collections/provider/collections_providers.dart';
import 'package:linkvault/features/collections/provider/new_collection_links_provider.dart';
import 'package:linkvault/features/collections/repository/collections_repository.dart';
import 'package:linkvault/features/feed/presentation/widgets/link_card_display_formatters.dart';
import 'package:linkvault/features/feed/repository/link_entities.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/widgets/app_toaster.dart';

class AddCollectionPage extends ConsumerStatefulWidget {
  const AddCollectionPage({
    super.key,
    this.collectionId,
    this.sheetMode = false,
  });

  final int? collectionId;
  final bool sheetMode;

  @override
  ConsumerState<AddCollectionPage> createState() => _AddCollectionPageState();
}

class _AddCollectionPageState extends ConsumerState<AddCollectionPage> {
  final _titleController = TextEditingController();
  final _tagController = TextEditingController();
  final _draftTags = <String>{};

  /// Links picked for a new collection, in the order they were picked.
  final _pickedLinkIds = <int>{};
  var _selectedIconKey = 'folder';
  String? _selectedTag;
  var _saving = false;
  int? _hydratedId;

  @override
  void dispose() {
    _titleController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.collectionId;
    final editing = id == null
        ? const AsyncValue<Collection?>.data(null)
        : ref.watch(collectionProvider(id));
    final persisted =
        ref
            .watch(collectionFiltersProvider)
            .value
            ?.where((tag) => tag != allCollectionsFilter) ??
        const Iterable<String>.empty();
    final tags = {
      ...suggestedCollectionTags,
      ...persisted,
      ..._draftTags,
    }.toList(growable: false);
    editing.whenData(_hydrate);
    final links = id == null
        ? ref.watch(newCollectionLinksProvider).value ?? const <LinkWithTags>[]
        : const <LinkWithTags>[];
    final group = id == null ? null : _groupOf(id);

    return AddCollectionForm(
      sheetMode: widget.sheetMode,
      isEditing: id != null,
      saving: _saving,
      titleController: _titleController,
      selectedIconKey: _selectedIconKey,
      selectedTag: _selectedTag,
      imageUrls: group?.previewImageUrls ?? _pickedImages(links),
      linkCount: group?.count ?? _pickedLinkIds.length,
      links: links,
      pickedLinkIds: _pickedLinkIds,
      onToggleLink: (linkId) => setState(() {
        if (!_pickedLinkIds.remove(linkId)) _pickedLinkIds.add(linkId);
      }),
      // Earlier picks keep their order (the first one leads the cover).
      onPickLinks: (ids) => setState(
        () => _pickedLinkIds
          ..retainAll(ids)
          ..addAll(ids),
      ),
      onClose: _close,
      onIconSelected: (key) => setState(() => _selectedIconKey = key),
      onChooseIcon: _pickIcon,
      onChooseTags: () => _pickTag(tags),
      onSave: _saving ? null : _save,
    );
  }

  CollectionWithCount? _groupOf(int id) {
    final groups = ref.watch(collectionsProvider).value ?? const [];
    return groups.where((group) => group.collection.id == id).firstOrNull;
  }

  /// Cover pictures of the picked links, first pick first (it takes the
  /// mosaic's large tile).
  List<String?> _pickedImages(List<LinkWithTags> links) {
    final byId = {for (final link in links) link.link.id: link};
    return [
      for (final linkId in _pickedLinkIds)
        if (byId[linkId] case final link?) linkPreviewImageUrl(link),
    ];
  }

  void _hydrate(Collection? collection) {
    if (collection == null || _hydratedId == collection.id) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _hydratedId == collection.id) return;
      setState(() {
        _titleController.text = collection.title;
        _selectedIconKey = collection.iconKey;
        _selectedTag = collection.tagName.isEmpty ? null : collection.tagName;
        if (_selectedTag != null) _draftTags.add(_selectedTag!);
        _hydratedId = collection.id;
      });
    });
  }

  Future<void> _pickTag(List<String> tags) {
    return showAddLinkTagsSheet(
      context: context,
      availableTags: tags,
      selectedTags: {?_selectedTag},
      controller: _tagController,
      singleSelection: true,
      onAdd: (rawValue) {
        final tag = normalizeTagName(rawValue);
        if (tag == null) return;
        setState(() {
          _draftTags.add(tag);
          _selectedTag = tag;
          _tagController.clear();
        });
      },
      onToggle: (tag) {
        setState(() => _selectedTag = _selectedTag == tag ? null : tag);
      },
    );
  }

  Future<void> _pickIcon() async {
    final iconKey = await showCollectionIconPickerSheet(
      context: context,
      selectedIconKey: _selectedIconKey,
    );
    if (mounted && iconKey != null) {
      setState(() => _selectedIconKey = iconKey);
    }
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      final message = linkVaultLocalizationsOf(context).collectionNameRequired;
      showAppToast(context, message, tone: AppToastTone.error);
      return;
    }
    setState(() => _saving = true);
    try {
      final savedId = await saveCollectionDraft(
        ref.read(collectionsRepositoryProvider),
        id: widget.collectionId,
        title: title,
        iconKey: _selectedIconKey,
        tagName: _selectedTag,
        linkIds: _pickedLinkIds,
      );
      if (mounted) _close(savedId);
    } catch (error) {
      if (mounted) showErrorToast(context, error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _close([int? savedId]) {
    if (widget.sheetMode) {
      Navigator.of(context, rootNavigator: true).pop(savedId);
      return;
    }
    context.go('/collections');
  }
}
