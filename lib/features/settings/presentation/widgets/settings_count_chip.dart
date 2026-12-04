import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/shared/presentation/widgets/frosted_pill.dart';

/// A small frosted chip on the library card that names a part of the
/// library, says how many it holds and opens it.
class SettingsCountChip extends StatelessWidget {
  const SettingsCountChip({
    super.key,
    required this.label,
    required this.onTap,
    this.count,
  });

  final String label;
  final int? count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final secondary = LinkVaultThemeTokens.secondaryInk(context);
    return FrostedPill(
      height: 36,
      strength: 1.25,
      padding: const EdgeInsets.fromLTRB(14, 0, 8, 0),
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: textTheme.labelLarge?.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (count != null) ...[
            const SizedBox(width: 6),
            Text(
              '$count',
              style: textTheme.labelLarge?.copyWith(
                fontSize: 13,
                color: secondary,
              ),
            ),
          ],
          const SizedBox(width: 2),
          Icon(Icons.chevron_right_rounded, size: 18, color: secondary),
        ],
      ),
    );
  }
}
