import 'package:linkvault/shared/presentation/widgets/keyboard_aware_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/features/collections/presentation/widget/collection_link_picker_filter.dart';
import 'package:linkvault/features/collections/presentation/widget/collection_link_picker_list.dart';
import 'package:linkvault/features/collections/provider/collections_providers.dart';
import 'package:linkvault/features/feed/presentation/widgets/feed_filter_rail.dart';
import 'package:linkvault/features/feed/repository/link_entities.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/widgets/library_pill_text_field.dart';
import 'package:linkvault/shared/presentation/widgets/sheet_grab_handle.dart';

Future<List<int>?> showCollectionLinkPickerSheet({
  required BuildContext context,
  required int collectionId,
  Set<int> initialSelectedIds = const {},
}) {
  return showKeyboardAwareSheet<List<int>>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: .36),
    builder: (context) {
      return SizedBox(
        height: MediaQuery.sizeOf(context).height * .83,
        child: CollectionLinkPickerSheet(
          collectionId: collectionId,
          initialSelectedIds: initialSelectedIds,
        ),
      );
    },
  );
}

class CollectionLinkPickerSheet extends ConsumerStatefulWidget {
  const CollectionLinkPickerSheet({
    super.key,
    required this.collectionId,
    this.initialSelectedIds = const {},
  });
  final int collectionId;

  /// Links already picked; they start checked.
  final Set<int> initialSelectedIds;
  @override
  ConsumerState<CollectionLinkPickerSheet> createState() =>
      _CollectionLinkPickerSheetState();
}

class _CollectionLinkPickerSheetState
    extends ConsumerState<CollectionLinkPickerSheet> {
  final _searchController = TextEditingController();
  late final _selectedIds = {...widget.initialSelectedIds};
  var _query = '';
  var _tag = pickerAllTagsFilter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = linkVaultLocalizationsOf(context);
    final links = ref.watch(
      availableCollectionLinksProvider(widget.collectionId),
    );
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Material(
      key: const Key('collection-link-picker-sheet'),
      color: LinkVaultThemeTokens.background(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: EdgeInsets.fromLTRB(32, 10, 32, 16 + bottomInset),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(child: SheetGrabHandle()),
            const SizedBox(height: 22),
            _header(context),
            const SizedBox(height: 20),
            LibraryPillTextField(
              controller: _searchController,
              fieldKey: const Key('collection-link-search'),
              hintText: localizations.searchLink,
              fontSize: 12,
              unfocusOnTapOutside: false,
              onChanged: (value) => setState(() => _query = value),
            ),
            Expanded(
              child: links.when(
                data: _body,
                error: (_, _) =>
                    Center(child: Text(localizations.databaseError)),
                loading: () => Center(
                  child: CircularProgressIndicator(
                    color: LinkVaultColors.primary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    final count = _selectedIds.length;
    final localizations = linkVaultLocalizationsOf(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            localizations.selectLinks,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        TextButton(
          key: const Key('collection-link-picker-done'),
          onPressed: () {
            Navigator.of(context).pop(_selectedIds.toList(growable: false));
          },
          style: TextButton.styleFrom(foregroundColor: LinkVaultColors.primary),
          child: Text(localizations.selectedDone(count)),
        ),
      ],
    );
  }

  /// The tag chips (when any link has a tag) above the matching links.
  Widget _body(List<LinkWithTags> items) {
    final tags = pickerTagFilters(items);
    final tag = tags.contains(_tag) ? _tag : pickerAllTagsFilter;
    final links = filterPickerLinks(items, query: _query, tag: tag);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (tags.length > 1) ...[
          const SizedBox(height: 14),
          FeedFilterRail(
            key: const Key('collection-link-tag-filters'),
            filters: tags,
            selectedFilter: tag,
            onSelected: (value) => setState(() => _tag = value),
          ),
        ],
        const SizedBox(height: 20),
        Expanded(
          child: CollectionLinkPickerList(
            links: links,
            selectedIds: _selectedIds,
            onToggle: _toggle,
          ),
        ),
      ],
    );
  }

  void _toggle(int id) {
    setState(() {
      _selectedIds.contains(id)
          ? _selectedIds.remove(id)
          : _selectedIds.add(id);
    });
  }
}
