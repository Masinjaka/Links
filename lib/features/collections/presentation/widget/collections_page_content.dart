import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:linkvault/features/collections/presentation/widget/collections_empty_state.dart';
import 'package:linkvault/features/collections/presentation/widget/collections_focus_carousel.dart';
import 'package:linkvault/features/collections/presentation/widget/collections_grid.dart';
import 'package:linkvault/features/collections/provider/collection_view_provider.dart';
import 'package:linkvault/features/collections/repository/collections_repository.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_list_skeleton.dart';

/// The Collections tab below its header: the grid or the focus list, as
/// [view] says, or the empty, error and loading states.
class CollectionsPageContent extends StatelessWidget {
  const CollectionsPageContent({
    super.key,
    required this.collections,
    required this.view,
    required this.onOpen,
    required this.onToggleSelection,
    this.selectionMode = false,
    this.selectedIds = const <int>{},
  });

  final AsyncValue<List<CollectionWithCount>> collections;
  final CollectionLinksView view;
  final ValueChanged<CollectionWithCount> onOpen;
  final ValueChanged<CollectionWithCount> onToggleSelection;
  final bool selectionMode;
  final Set<int> selectedIds;

  static const _inset = EdgeInsets.fromLTRB(24, 8, 24, 0);

  @override
  Widget build(BuildContext context) {
    return collections.when(
      skipLoadingOnReload: true,
      data: (items) {
        if (items.isEmpty) {
          return const Padding(
            padding: _inset,
            child: SingleChildScrollView(child: CollectionsEmptyState()),
          );
        }
        return switch (view) {
          CollectionLinksView.board => Padding(
            padding: const EdgeInsets.only(top: 8),
            child: CollectionsGrid(
              items: items,
              selectionMode: selectionMode,
              selectedIds: selectedIds,
              // Clears the navigation bar, or the archive action.
              bottomPadding:
                  MediaQuery.paddingOf(context).bottom +
                  (selectionMode ? 110 : 24),
              onOpen: onOpen,
              onToggleSelection: onToggleSelection,
            ),
          ),
          CollectionLinksView.list => Padding(
            padding: _inset,
            child: CollectionsFocusCarousel(
              items: items,
              selectionMode: selectionMode,
              selectedIds: selectedIds,
              onOpen: onOpen,
              onToggleSelection: onToggleSelection,
            ),
          ),
        };
      },
      error: (_, _) => Padding(
        padding: _inset,
        child: Text(
          linkVaultLocalizationsOf(context).databaseError,
          style: Theme.of(context).textTheme.labelLarge,
        ),
      ),
      loading: () => const Padding(padding: _inset, child: FocusListSkeleton()),
    );
  }
}
