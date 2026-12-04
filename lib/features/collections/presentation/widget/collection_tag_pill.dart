import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/formatters/display_text.dart';
import 'package:linkvault/shared/presentation/widgets/frosted_pill.dart';

/// The collection's tag on its cover card ("+ Tag" while there is none).
/// Opens the tag picker.
class CollectionTagPill extends StatelessWidget {
  const CollectionTagPill({super.key, required this.tag, required this.onTap});

  final String? tag;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final value = tag;
    final color = value == null
        ? LinkVaultThemeTokens.secondaryInk(context)
        : LinkVaultThemeTokens.ink(context);
    return FrostedPill(
      key: const Key('collection-tag-picker-button'),
      height: 30,
      strength: 1.5,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (value == null) ...[
            Icon(Icons.add_rounded, size: 16, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            value?.sentenceDisplayText ?? linkVaultLocalizationsOf(context).tag,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
