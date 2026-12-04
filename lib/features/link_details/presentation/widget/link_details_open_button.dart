import 'package:flutter/material.dart';

import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/widgets/compact_pill_button.dart';

class LinkDetailsOpenButton extends StatelessWidget {
  const LinkDetailsOpenButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return CompactPillButton(
      key: const Key('link-details-open'),
      label: linkVaultLocalizationsOf(context).openLink,
      icon: Icons.open_in_new_rounded,
      height: 46,
      expand: true,
      onPressed: onPressed,
    );
  }
}
