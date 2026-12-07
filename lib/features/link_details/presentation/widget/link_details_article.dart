import 'package:flutter/material.dart';

import 'package:linkvault/core/text/stored_text.dart';
import 'package:linkvault/features/ai_summary/presentation/widgets/ai_summary_section.dart';
import 'package:linkvault/features/feed/repository/link_entities.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_editor.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_tag_editor.dart';
import 'package:linkvault/features/link_details/presentation/widget/personal_note_editor.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/wash_tint.dart';

/// Everything under the title and actions: the summary on a card (three
/// lines, then Show more), the tags and the note. The summary's label takes
/// the picture's colour ([wash]).
class LinkDetailsArticle extends StatelessWidget {
  const LinkDetailsArticle({
    super.key,
    required this.link,
    required this.editor,
    required this.wash,
    required this.onSaveNote,
  });

  final LinkWithTags link;
  final LinkDetailsEditor editor;
  final Color? wash;
  final ValueChanged<String> onSaveNote;

  @override
  Widget build(BuildContext context) {
    final item = link.link;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AiSummarySection(
            link: link,
            fallback: item.description.cleanParagraph,
            label: WashTint.label(context, wash),
          ),
          const SizedBox(height: 16),
          LinkDetailsTagEditor(
            tags: link.tags,
            onAdd: editor.addTag,
            onRemove: editor.removeTag,
          ),
          const SizedBox(height: 12),
          PersonalNoteEditor(initialNote: item.note, onSave: onSaveNote),
        ],
      ),
    );
  }
}
