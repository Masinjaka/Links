import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/core/text/stored_text.dart';
import 'package:linkvault/features/ai_summary/presentation/widgets/ai_summary_section.dart';
import 'package:linkvault/features/feed/repository/link_entities.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_editor.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_kicker.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_meta_line.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_quick_actions.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_tag_editor.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_menu_action.dart';
import 'package:linkvault/features/link_details/presentation/widget/personal_note_editor.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/wash_tint.dart';
import 'package:linkvault/shared/presentation/widgets/inline_edit_field.dart';

/// Everything under the hero, laid out like the top of an article: site and
/// collection, the headline (editable in place), reading time, the quick
/// actions, the summary as a standfirst, then tags and the note. Labels
/// and the standfirst's rule take the picture's colour ([wash]).
class LinkDetailsArticle extends StatelessWidget {
  const LinkDetailsArticle({
    super.key,
    required this.link,
    required this.editor,
    required this.wash,
    required this.onAction,
    required this.onOptions,
    required this.onSaveNote,
    this.collectionName,
    this.collectionId,
  });

  final LinkWithTags link;
  final LinkDetailsEditor editor;
  final Color? wash;
  final ValueChanged<LinkMenuAction> onAction;
  final VoidCallback onOptions;
  final ValueChanged<String> onSaveNote;
  final String? collectionName;
  final int? collectionId;

  @override
  Widget build(BuildContext context) {
    final text = linkVaultLocalizationsOf(context);
    final item = link.link;
    final label = WashTint.label(context, wash);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 6, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LinkDetailsKicker(
            url: item.displayUrl,
            color: label,
            iconUrl: item.faviconUrl,
            collectionName: collectionName,
            collectionId: collectionId,
            onSaveUrl: editor.saveUrl,
            onCollectionSelected: editor.setCollection,
          ),
          const SizedBox(height: 2),
          InlineEditField(
            fieldKey: const Key('link-details-title-field'),
            value: item.title.cleanLine,
            semanticLabel: text.linkTitleLabel,
            onSave: editor.saveTitle,
            maxLines: 5,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: LinkVaultThemeTokens.ink(context),
              fontSize: 28,
              fontWeight: FontWeight.w800,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 6),
          LinkDetailsMetaLine(
            readingTime: item.readingTime,
            addedAt: item.createdAt,
          ),
          const SizedBox(height: 16),
          LinkDetailsQuickActions(
            link: item,
            onSelected: onAction,
            onOptions: onOptions,
          ),
          const SizedBox(height: 22),
          AiSummarySection(
            link: link,
            fallback: item.description.cleanParagraph,
            rule: WashTint.rule(context, wash),
            label: label,
          ),
          const SizedBox(height: 20),
          LinkDetailsTagEditor(
            tags: link.tags,
            onAdd: editor.addTag,
            onRemove: editor.removeTag,
          ),
          const SizedBox(height: 14),
          PersonalNoteEditor(initialNote: item.note, onSave: onSaveNote),
        ],
      ),
    );
  }
}
