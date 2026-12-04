import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';

/// Label above the summary text: "AI TL;DR" with a sparkle when the text is
/// AI-written, plain "Summary" when it is the page's own description.
class AiSummaryHeading extends StatelessWidget {
  const AiSummaryHeading({
    super.key,
    required this.title,
    required this.ai,
    this.trailing,
    this.color,
  });

  final String title;
  final bool ai;
  final Widget? trailing;

  /// Icon and title colour (accent icon and ink title when null).
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 28,
      child: Row(
        children: [
          if (ai) ...[
            Icon(
              Icons.auto_awesome_rounded,
              size: 15,
              color: color ?? LinkVaultThemeTokens.primary(context),
            ),
            const SizedBox(width: 6),
          ],
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: color ?? LinkVaultThemeTokens.ink(context),
                fontWeight: FontWeight.w800,
                letterSpacing: color == null ? null : .6,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
