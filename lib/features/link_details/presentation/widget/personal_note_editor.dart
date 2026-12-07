import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';

class PersonalNoteEditor extends StatefulWidget {
  const PersonalNoteEditor({
    super.key,
    required this.initialNote,
    required this.onSave,
  });

  final String initialNote;
  final ValueChanged<String> onSave;

  @override
  State<PersonalNoteEditor> createState() => _PersonalNoteEditorState();
}

class _PersonalNoteEditorState extends State<PersonalNoteEditor> {
  late final _controller = TextEditingController(text: widget.initialNote);
  late final _focusNode = FocusNode()..addListener(_saveOnBlur);

  @override
  void didUpdateWidget(PersonalNoteEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialNote != widget.initialNote &&
        _controller.text != widget.initialNote) {
      _controller.text = widget.initialNote;
    }
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_saveOnBlur)
      ..dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ink = Theme.of(context).colorScheme.onSurface;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: ink.withValues(alpha: .06),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            linkVaultLocalizationsOf(context).note,
            style: textTheme.labelMedium?.copyWith(
              color: LinkVaultThemeTokens.secondaryInk(context, alpha: .6),
            ),
          ),
          TextField(
            key: const Key('link-details-note'),
            controller: _controller,
            focusNode: _focusNode,
            minLines: 1,
            maxLines: 6,
            cursorColor: ink,
            style: textTheme.bodyMedium?.copyWith(
              color: ink,
              fontSize: 15,
              height: 1.4,
            ),
            onTapOutside: (_) {
              _focusNode.unfocus();
            },
            decoration: InputDecoration(
              hintText: linkVaultLocalizationsOf(context).addNote,
              hintStyle: textTheme.bodyMedium?.copyWith(
                color: LinkVaultThemeTokens.secondaryInk(context),
                fontSize: 15,
                height: 1.4,
              ),
              isCollapsed: true,
              contentPadding: const EdgeInsets.only(top: 4),
              border: InputBorder.none,
            ),
          ),
        ],
      ),
    );
  }

  void _saveOnBlur() {
    if (!_focusNode.hasFocus && _controller.text != widget.initialNote) {
      widget.onSave(_controller.text);
    }
  }
}
