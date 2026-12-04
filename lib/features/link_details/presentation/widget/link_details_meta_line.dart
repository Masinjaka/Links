import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/formatters/display_text.dart';

/// "45 min read · Added Dec 2" under the headline; the reading time only
/// when the page gave one.
class LinkDetailsMetaLine extends StatelessWidget {
  const LinkDetailsMetaLine({
    super.key,
    required this.readingTime,
    required this.addedAt,
  });

  final String readingTime;
  final DateTime addedAt;

  @override
  Widget build(BuildContext context) {
    final secondary = LinkVaultThemeTokens.secondaryInk(context);
    final dates = MaterialLocalizations.of(context);
    final local = addedAt.toLocal();
    final date = local.year == DateTime.now().year
        ? dates.formatShortMonthDay(local)
        : dates.formatMediumDate(local);
    final reading = readingTime.trim();
    final parts = [
      if (reading.isNotEmpty) reading.sentenceDisplayText,
      linkVaultLocalizationsOf(context).addedOn(date),
    ];
    return Row(
      children: [
        Icon(Icons.schedule_rounded, size: 15, color: secondary),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            parts.join(' · '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: secondary, fontSize: 13),
          ),
        ),
      ],
    );
  }
}
