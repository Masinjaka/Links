import 'package:flutter/material.dart';

import 'package:linkvault/features/collections/presentation/widget/collection_icon_choice.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/widgets/frosted_pill.dart';

/// A few collection icons as one-tap choices (the chosen one first when it
/// isn't among them) and a button that opens every icon.
class CollectionIconRail extends StatelessWidget {
  const CollectionIconRail({
    super.key,
    required this.selectedIconKey,
    required this.onSelected,
    required this.onMore,
  });

  final String selectedIconKey;
  final ValueChanged<String> onSelected;
  final VoidCallback onMore;

  static const quickKeys = [
    'folder',
    'bookmark',
    'terminal',
    'palette',
    'travel',
  ];

  @override
  Widget build(BuildContext context) {
    final keys = quickKeys.contains(selectedIconKey)
        ? quickKeys
        : [selectedIconKey, ...quickKeys.take(quickKeys.length - 1)];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (final key in keys)
          CollectionIconChoice(
            iconKey: key,
            selected: key == selectedIconKey,
            onTap: () => onSelected(key),
          ),
        FrostedPill(
          key: const Key('collection-icon-selector'),
          height: CollectionIconChoice.size,
          width: CollectionIconChoice.size,
          strength: 1.25,
          tooltip: linkVaultLocalizationsOf(context).moreIcons,
          onTap: onMore,
          child: const Icon(Icons.more_horiz_rounded, size: 20),
        ),
      ],
    );
  }
}
