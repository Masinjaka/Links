import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/features/collections/presentation/widget/collection_icon_catalog.dart';
import 'package:linkvault/shared/presentation/formatters/display_text.dart';

/// One round icon choice of the collection sheet; the chosen one is ringed
/// in the accent.
class CollectionIconChoice extends StatelessWidget {
  const CollectionIconChoice({
    super.key,
    required this.iconKey,
    required this.selected,
    required this.onTap,
  });

  final String iconKey;
  final bool selected;
  final VoidCallback onTap;

  static const size = 44.0;

  @override
  Widget build(BuildContext context) {
    final primary = LinkVaultThemeTokens.primary(context);
    final ink = LinkVaultThemeTokens.ink(context);
    return Semantics(
      button: true,
      selected: selected,
      label: collectionIconLabelForKey(iconKey).sentenceDisplayText,
      child: Material(
        color: selected
            ? primary.withValues(alpha: .2)
            : ink.withValues(alpha: .1),
        shape: CircleBorder(
          side: selected
              ? BorderSide(color: primary, width: 2)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: ValueKey('collection-icon-choice-$iconKey'),
          onTap: onTap,
          child: SizedBox.square(
            dimension: size,
            child: Icon(collectionIconForKey(iconKey), size: 20, color: ink),
          ),
        ),
      ),
    );
  }
}
