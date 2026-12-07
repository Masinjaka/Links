import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';

/// Summary text cut at [maxLines] with "Show more" under it when it runs
/// longer. Opened, the whole text is selectable and "Show less" folds it
/// back. Short text shows whole, with neither.
class AiSummaryExpandableText extends StatefulWidget {
  const AiSummaryExpandableText(this.text, {super.key, this.maxLines = 3});

  final String text;
  final int maxLines;

  @override
  State<AiSummaryExpandableText> createState() =>
      _AiSummaryExpandableTextState();
}

class _AiSummaryExpandableTextState extends State<AiSummaryExpandableText> {
  var _open = false;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final style = textTheme.bodyMedium?.copyWith(
      color: LinkVaultThemeTokens.ink(context).withValues(alpha: .9),
      fontSize: 15,
      height: 1.5,
    );
    return LayoutBuilder(
      builder: (context, box) {
        final painter = TextPainter(
          text: TextSpan(text: widget.text, style: style),
          maxLines: widget.maxLines,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: box.maxWidth);
        final long = painter.didExceedMaxLines;
        painter.dispose();
        final strings = linkVaultLocalizationsOf(context);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_open || !long)
              SelectableText(widget.text, style: style)
            else
              Text(
                widget.text,
                maxLines: widget.maxLines,
                overflow: TextOverflow.ellipsis,
                style: style,
              ),
            if (long)
              InkWell(
                key: const Key('ai-summary-show-more'),
                onTap: () => setState(() => _open = !_open),
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.only(top: 6, bottom: 2),
                  child: Text(
                    _open ? strings.showLess : strings.showMore,
                    style: textTheme.labelLarge?.copyWith(
                      color: LinkVaultThemeTokens.secondaryInk(context),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
