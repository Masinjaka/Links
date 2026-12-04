import 'package:flutter/material.dart';

import 'package:linkvault/features/add_link/presentation/widget/add_link_note_field.dart';
import 'package:linkvault/features/add_link/presentation/widget/add_link_tags_pill.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/widgets/frosted_pill.dart';

/// Optional extras of a link, kept small: a tags pill and a note pill side
/// by side. The note opens a field right under them (and stays open once
/// it has text).
class AddLinkExtras extends StatefulWidget {
  const AddLinkExtras({
    super.key,
    required this.availableTags,
    required this.selectedTags,
    required this.tagController,
    required this.onAddTag,
    required this.onToggleTag,
    required this.noteController,
  });

  final List<String> availableTags;
  final Set<String> selectedTags;
  final TextEditingController tagController;
  final ValueChanged<String> onAddTag;
  final ValueChanged<String> onToggleTag;
  final TextEditingController noteController;

  @override
  State<AddLinkExtras> createState() => _AddLinkExtrasState();
}

class _AddLinkExtrasState extends State<AddLinkExtras> {
  final _noteFocus = FocusNode();
  var _noteOpen = false;

  @override
  void dispose() {
    _noteFocus.dispose();
    super.dispose();
  }

  void _openNote() {
    setState(() => _noteOpen = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _noteFocus.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = linkVaultLocalizationsOf(context);
    final showNote = _noteOpen || widget.noteController.text.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: AddLinkTagsPill(
                availableTags: widget.availableTags,
                selectedTags: widget.selectedTags,
                controller: widget.tagController,
                onAdd: widget.onAddTag,
                onToggle: widget.onToggleTag,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FrostedPill(
                key: const Key('add-link-note-button'),
                strength: .75,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                onTap: _openNote,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.edit_note_rounded, size: 20),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        showNote ? strings.note : strings.addNote,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        if (showNote) ...[
          const SizedBox(height: 10),
          AddLinkNoteField(
            controller: widget.noteController,
            focusNode: _noteFocus,
          ),
        ],
      ],
    );
  }
}
