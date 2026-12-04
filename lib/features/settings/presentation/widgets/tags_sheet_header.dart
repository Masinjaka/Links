import 'package:flutter/material.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';

class TagsSheetHeader extends StatelessWidget {
  const TagsSheetHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            linkVaultLocalizationsOf(context).tags.toUpperCase(),
            style: Theme.of(context).textTheme.displayMedium,
          ),
        ),
      ],
    );
  }
}
