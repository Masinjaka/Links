import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/core/text/stored_text.dart';
import 'package:linkvault/features/ai_summary/presentation/widgets/ai_summary_section.dart';
import 'package:linkvault/features/feed/repository/link_entities.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_editor.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_media.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/formatters/display_text.dart';
import 'package:linkvault/shared/presentation/widgets/inline_edit_field.dart';

/// Picture or video, then the title and address (both editable in place),
/// the summary (AI TL;DR, or the page description until there is one) and
/// the reading time.
class LinkDetailsSummaryCard extends StatelessWidget {
  const LinkDetailsSummaryCard({
    super.key,
    required this.link,
    required this.editor,
    required this.onOptions,
    required this.onOpenExternally,
  });

  final LinkWithTags link;
  final LinkDetailsEditor editor;
  final VoidCallback onOptions;
  final VoidCallback onOpenExternally;

  @override
  Widget build(BuildContext context) {
    final text = linkVaultLocalizationsOf(context);
    final textTheme = Theme.of(context).textTheme;
    final ink = LinkVaultThemeTokens.ink(context);
    final secondary = LinkVaultThemeTokens.secondaryInk(context);
    final description = link.link.description.cleanParagraph;
    final readingTime = link.link.readingTime.trim();
    return Material(
      color: LinkVaultThemeTokens.surface(context),
      borderRadius: BorderRadius.circular(26),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LinkDetailsMedia(
              link: link,
              onOptions: onOptions,
              onOpenExternally: onOpenExternally,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 12, 10, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  InlineEditField(
                    fieldKey: const Key('link-details-title-field'),
                    value: link.link.title.cleanLine,
                    semanticLabel: text.linkTitleLabel,
                    onSave: editor.saveTitle,
                    style: textTheme.titleMedium?.copyWith(
                      color: ink,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                    ),
                  ),
                  InlineEditField(
                    fieldKey: const Key('link-details-url-field'),
                    value: link.link.displayUrl,
                    semanticLabel: text.linkUrlLabel,
                    onSave: editor.saveUrl,
                    maxLines: 2,
                    keyboardType: TextInputType.url,
                    style: textTheme.bodySmall?.copyWith(
                      color: secondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  AiSummarySection(link: link, fallback: description),
                  if (readingTime.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(
                          Icons.schedule_outlined,
                          size: 15,
                          color: secondary,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          readingTime.sentenceDisplayText,
                          style: textTheme.bodySmall?.copyWith(
                            color: secondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
