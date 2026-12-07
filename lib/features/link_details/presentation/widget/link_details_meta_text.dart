import 'package:flutter/material.dart';

import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/formatters/display_text.dart';

/// What the details sheet says about a link's length and age: its reading
/// time when the page gave one ("6 min read"), then when it was saved
/// ("Added Dec 2", with the year when it isn't this year's).
List<String> linkDetailsMetaParts(
  BuildContext context, {
  required String readingTime,
  required DateTime addedAt,
}) {
  final dates = MaterialLocalizations.of(context);
  final local = addedAt.toLocal();
  final date = local.year == DateTime.now().year
      ? dates.formatShortMonthDay(local)
      : dates.formatMediumDate(local);
  final reading = readingTime.trim();
  return [
    if (reading.isNotEmpty) reading.sentenceDisplayText,
    linkVaultLocalizationsOf(context).addedOn(date),
  ];
}
