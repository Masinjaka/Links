import 'package:flutter/material.dart';

import 'package:shimmer/shimmer.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';

/// Shimmering placeholder lines while the page is being summarized.
class AiSummaryLoadingLines extends StatelessWidget {
  const AiSummaryLoadingLines({super.key});

  @override
  Widget build(BuildContext context) {
    final base = LinkVaultThemeTokens.secondaryInk(context, alpha: .12);
    return Semantics(
      label: linkVaultLocalizationsOf(context).aiSummaryLoading,
      child: Shimmer.fromColors(
        baseColor: base,
        highlightColor: LinkVaultThemeTokens.surface(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final width in const [1.0, .92, .8, .6]) ...[
              FractionallySizedBox(
                widthFactor: width,
                child: Container(
                  height: 12,
                  decoration: BoxDecoration(
                    color: base,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
              const SizedBox(height: 9),
            ],
          ],
        ),
      ),
    );
  }
}
