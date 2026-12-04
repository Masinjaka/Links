import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/features/collections/presentation/widget/collection_details_commands.dart';
import 'package:linkvault/features/collections/presentation/widget/collection_link_selection_strip.dart';
import 'package:linkvault/features/collections/presentation/widget/collection_links_content.dart';
import 'package:linkvault/features/collections/presentation/widget/collection_menu_action.dart';
import 'package:linkvault/features/collections/presentation/widget/collection_options_sheet.dart';
import 'package:linkvault/features/collections/presentation/widget/collection_sheet_header.dart';
import 'package:linkvault/features/collections/provider/collection_view_provider.dart';
import 'package:linkvault/features/collections/provider/collections_providers.dart';
import 'package:linkvault/features/collections/repository/collections_repository.dart';
import 'package:linkvault/features/feed/presentation/widgets/link_card_display_formatters.dart';
import 'package:linkvault/features/feed/repository/link_entities.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/dominant_color_builder.dart';
import 'package:linkvault/shared/presentation/widgets/selection_action_rail.dart';
import 'package:linkvault/shared/presentation/widgets/spotlight_surface.dart';

class CollectionDetailsBody extends ConsumerStatefulWidget {
  const CollectionDetailsBody({
    super.key,
    required this.collection,
    required this.links,
    required this.sheetMode,
  });

  final CollectionWithCount collection;
  final List<LinkWithTags> links;
  final bool sheetMode;

  @override
  ConsumerState<CollectionDetailsBody> createState() =>
      _CollectionDetailsBodyState();
}

class _CollectionDetailsBodyState extends ConsumerState<CollectionDetailsBody> {
  final _selectedIds = <int>{};
  var _selectionMode = false;

  @override
  void didUpdateWidget(CollectionDetailsBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    final availableIds = widget.links.map((item) => item.link.id).toSet();
    _selectedIds.retainAll(availableIds);
  }

  @override
  Widget build(BuildContext context) {
    final commands = CollectionDetailsCommands(
      context: context,
      ref: ref,
      collection: widget.collection,
      sheetMode: widget.sheetMode,
    );
    final view = ref.watch(collectionLinksViewProvider);
    final links = widget.links;
    final selecting = _selectionMode && _selectedIds.isNotEmpty;
    final bottom =
        MediaQuery.paddingOf(context).bottom + (selecting ? 110 : 24);
    final content = Stack(
      children: [
        Column(
          children: [
            CollectionSheetHeader(
              collection: widget.collection.collection,
              linkCount: links.length,
              view: view,
              onViewChanged: ref
                  .read(collectionLinksViewProvider.notifier)
                  .select,
              onAddLinks: commands.addLink,
              onAction: (action) => _onAction(commands, action),
              onOptions: () => _showOptions(commands),
              onClose: widget.sheetMode ? null : commands.close,
              showActions: !_selectionMode,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: CollectionLinkSelectionStrip(
                visible: _selectionMode,
                allSelected:
                    links.isNotEmpty && _selectedIds.length == links.length,
                onSelectAll: _toggleAll,
                onCancel: _cancelSelection,
              ),
            ),
            Expanded(
              child: CollectionLinksContent(
                links: links,
                view: view,
                selectionMode: _selectionMode,
                selectedIds: _selectedIds,
                bottomPadding: bottom,
                onOpen: commands.openLink,
                onSelect: _select,
                onFavourite: commands.toggleLinkFavourite,
                onPin: commands.toggleLinkPin,
              ),
            ),
          ],
        ),
        if (selecting)
          SelectionActionRail(
            actions: [
              (
                'Remove from collection',
                Icons.link_off_rounded,
                _removeSelected,
              ),
            ],
          ),
      ],
    );
    final firstPicture = links
        .map((link) => linkPreviewImageUrl(link)?.trim() ?? '')
        .firstWhere((url) => url.isNotEmpty, orElse: () => '');
    return DominantColorBuilder(
      url: firstPicture,
      builder: (context, wash) => widget.sheetMode
          ? SpotlightSurface(
              key: const Key('collection-details-sheet-surface'),
              wash: wash,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              child: content,
            )
          : Scaffold(
              backgroundColor: LinkVaultThemeTokens.background(context),
              body: SpotlightSurface(
                wash: wash,
                child: SafeArea(bottom: false, child: content),
              ),
            ),
    );
  }

  void _onAction(
    CollectionDetailsCommands commands,
    CollectionMenuAction action,
  ) {
    if (action == CollectionMenuAction.selectLinks) {
      setState(() => _selectionMode = true);
      return;
    }
    commands.handleOption(action);
  }

  /// Long press (or a tap while selecting) selects a link.
  void _select(LinkWithTags link) {
    setState(() => _selectionMode = true);
    _toggle(link.link.id);
  }

  void _showOptions(CollectionDetailsCommands commands) {
    showCollectionOptionsSheet(
      context: context,
      collection: widget.collection.collection,
      onSelected: (action) => _onAction(commands, action),
    );
  }

  void _toggle(int id) {
    setState(() {
      _selectedIds.contains(id)
          ? _selectedIds.remove(id)
          : _selectedIds.add(id);
    });
  }

  void _toggleAll() {
    setState(() {
      if (_selectedIds.length == widget.links.length) {
        _selectedIds.clear();
      } else {
        _selectedIds.addAll(widget.links.map((item) => item.link.id));
      }
    });
  }

  void _cancelSelection() {
    setState(() {
      _selectionMode = false;
      _selectedIds.clear();
    });
  }

  Future<void> _removeSelected() async {
    final ids = _selectedIds.toSet();
    await ref
        .read(collectionsRepositoryProvider)
        .removeLinks(widget.collection.collection.id, ids);
    if (!mounted) return;
    setState(_selectedIds.clear);
  }
}
