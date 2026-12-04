import 'package:flutter/material.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';

class ArchivedSheetHeader extends StatelessWidget {
  const ArchivedSheetHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            linkVaultLocalizationsOf(context).archived.toUpperCase(),
            style: Theme.of(context).textTheme.displayMedium,
          ),
        ),
      ],
    );
  }
}
