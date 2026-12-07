import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/features/collections/provider/collection_view_provider.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';

/// Two small segments that switch a collection between the board and the
/// focus list. The chosen one is filled with ink.
class CollectionViewToggle extends StatelessWidget {
  const CollectionViewToggle({
    super.key,
    required this.value,
    required this.onChanged,
    this.keyPrefix = 'collection-view',
  });

  final CollectionLinksView value;
  final ValueChanged<CollectionLinksView> onChanged;

  /// Segments are keyed `<keyPrefix>-board` and `<keyPrefix>-list`.
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    final text = linkVaultLocalizationsOf(context);
    final ink = LinkVaultThemeTokens.ink(context);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: ink.withValues(alpha: .08),
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _segment(
              context,
              CollectionLinksView.board,
              Icons.dashboard_outlined,
              text.collectionViewBoard,
            ),
            _segment(
              context,
              CollectionLinksView.list,
              Icons.view_agenda_outlined,
              text.collectionViewList,
            ),
          ],
        ),
      ),
    );
  }

  Widget _segment(
    BuildContext context,
    CollectionLinksView option,
    IconData icon,
    String tooltip,
  ) {
    final selected = option == value;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          key: ValueKey('$keyPrefix-${option.name}'),
          color: selected
              ? LinkVaultThemeTokens.ink(context)
              : Colors.transparent,
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => onChanged(option),
            child: SizedBox(
              width: 36,
              height: 34,
              child: Icon(
                icon,
                size: 17,
                color: selected
                    ? LinkVaultThemeTokens.onInk(context)
                    : LinkVaultThemeTokens.secondaryInk(context),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
