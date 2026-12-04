import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';

/// Small uppercase label over a group of choices in a sheet.
class SheetSectionLabel extends StatelessWidget {
  const SheetSectionLabel(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
      child: Text(
        label.toUpperCase(),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: LinkVaultThemeTokens.secondaryInk(context, alpha: .7),
          fontWeight: FontWeight.w800,
          letterSpacing: .8,
        ),
      ),
    );
  }
}
