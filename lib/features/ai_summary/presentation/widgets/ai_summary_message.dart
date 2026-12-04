import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';

/// Quiet explanatory line inside the TL;DR section.
class AiSummaryMessage extends StatelessWidget {
  const AiSummaryMessage(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Text(
      message,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: LinkVaultThemeTokens.secondaryInk(context),
        fontSize: 13,
      ),
    );
  }
}
