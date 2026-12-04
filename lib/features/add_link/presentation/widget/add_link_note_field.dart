import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';

/// Frosted note field of the add-link sheet, opened from its note pill.
class AddLinkNoteField extends StatelessWidget {
  const AddLinkNoteField({super.key, required this.controller, this.focusNode});

  final TextEditingController controller;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final ink = LinkVaultThemeTokens.ink(context);
    final textTheme = Theme.of(context).textTheme;
    return Container(
      key: const Key('add-link-note-container'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: ink.withValues(alpha: .06),
        borderRadius: BorderRadius.circular(22),
      ),
      child: TextField(
        key: const Key('add-link-note-field'),
        controller: controller,
        focusNode: focusNode,
        minLines: 2,
        maxLines: 6,
        cursorColor: ink,
        textCapitalization: TextCapitalization.sentences,
        style: textTheme.bodyMedium?.copyWith(color: ink),
        decoration: InputDecoration(
          hintText: linkVaultLocalizationsOf(context).addNote,
          hintStyle: textTheme.bodyMedium?.copyWith(
            color: LinkVaultThemeTokens.secondaryInk(context),
          ),
          isCollapsed: true,
          border: InputBorder.none,
        ),
      ),
    );
  }
}
