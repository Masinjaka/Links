import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/core/database/app_database.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/formatters/display_text.dart';
import 'package:linkvault/shared/presentation/widgets/library_pill_text_field.dart';

/// Tags edited in place: each chip removes itself, and the field below
/// adds a tag on submit.
class LinkDetailsTagEditor extends StatefulWidget {
  const LinkDetailsTagEditor({
    super.key,
    required this.tags,
    required this.onAdd,
    required this.onRemove,
  });

  final List<Tag> tags;
  final Future<void> Function(String tag) onAdd;
  final Future<void> Function(String tag) onRemove;

  @override
  State<LinkDetailsTagEditor> createState() => _LinkDetailsTagEditorState();
}

class _LinkDetailsTagEditorState extends State<LinkDetailsTagEditor> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit(String value) {
    if (value.trim().isEmpty) return;
    _controller.clear();
    widget.onAdd(value);
  }

  @override
  Widget build(BuildContext context) {
    final text = linkVaultLocalizationsOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          text.tags,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        if (widget.tags.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final tag in widget.tags) _chip(context, tag)],
          ),
        ],
        const SizedBox(height: 12),
        LibraryPillTextField(
          controller: _controller,
          fieldKey: const Key('link-details-tag-field'),
          hintText: text.addTagHint,
          textInputAction: TextInputAction.done,
          autocorrect: false,
          onSubmitted: _submit,
          trailing: IconButton(
            key: const Key('link-details-add-tag'),
            tooltip: text.addTagHint,
            visualDensity: VisualDensity.compact,
            onPressed: () => _submit(_controller.text),
            icon: Icon(
              Icons.add_rounded,
              size: 20,
              color: LinkVaultThemeTokens.primary(context),
            ),
          ),
        ),
      ],
    );
  }

  Widget _chip(BuildContext context, Tag tag) {
    final onInk = LinkVaultThemeTokens.onInk(context);
    final label = tag.name.sentenceDisplayText;
    return Material(
      color: LinkVaultThemeTokens.ink(context),
      shape: const StadiumBorder(),
      child: InkWell(
        key: ValueKey('link-details-remove-tag-${tag.name}'),
        customBorder: const StadiumBorder(),
        onTap: () => widget.onRemove(tag.name),
        child: Semantics(
          button: true,
          label: linkVaultLocalizationsOf(context).removeTag(label),
          excludeSemantics: true,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 7, 10, 7),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: Theme.of(
                    context,
                  ).textTheme.labelSmall?.copyWith(color: onInk, fontSize: 12),
                ),
                const SizedBox(width: 6),
                Icon(Icons.close_rounded, size: 14, color: onInk),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
