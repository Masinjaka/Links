import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/core/database/app_database.dart';
import 'package:linkvault/features/add_link/domain/tag_name_normalizer.dart';
import 'package:linkvault/features/add_link/presentation/widget/add_link_tags_sheet.dart';
import 'package:linkvault/features/add_link/provider/add_link_providers.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/formatters/display_text.dart';
import 'package:linkvault/shared/presentation/widgets/frosted_pill.dart';

/// The link's tags as frosted chips (tap one to remove it), then "Add tags",
/// which opens the same tag picker as the New link sheet; changes save at
/// once.
class LinkDetailsTagEditor extends ConsumerStatefulWidget {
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
  ConsumerState<LinkDetailsTagEditor> createState() =>
      _LinkDetailsTagEditorState();
}

class _LinkDetailsTagEditorState extends ConsumerState<LinkDetailsTagEditor> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _pick(List<String> saved) {
    // What the link has while the picker is open (it toggles both ways).
    final current = {for (final tag in widget.tags) tag.name};
    showAddLinkTagsSheet(
      context: context,
      availableTags: {...suggestedLinkTags, ...saved, ...current}.toList(),
      selectedTags: {...current},
      controller: _controller,
      onAdd: (tag) {
        current.add(tag);
        widget.onAdd(tag);
      },
      onToggle: (tag) {
        if (current.remove(tag)) {
          widget.onRemove(tag);
        } else {
          current.add(tag);
          widget.onAdd(tag);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = linkVaultLocalizationsOf(context);
    final textTheme = Theme.of(context).textTheme;
    final saved = ref.watch(addLinkAvailableTagsProvider).value ?? const [];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final tag in widget.tags) _chip(context, tag),
        FrostedPill(
          key: const Key('link-details-add-tag'),
          height: 32,
          strength: .6,
          padding: const EdgeInsets.fromLTRB(10, 0, 14, 0),
          onTap: () => _pick(saved),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.add_rounded, size: 16),
              const SizedBox(width: 4),
              Text(strings.addTags, style: textTheme.labelMedium),
            ],
          ),
        ),
      ],
    );
  }

  Widget _chip(BuildContext context, Tag tag) {
    final label = tag.name.lowerDisplayText;
    return Semantics(
      button: true,
      label: linkVaultLocalizationsOf(context).removeTag(label),
      excludeSemantics: true,
      child: FrostedPill(
        key: ValueKey('link-details-remove-tag-${tag.name}'),
        height: 32,
        strength: 1.5,
        padding: const EdgeInsets.fromLTRB(12, 0, 9, 0),
        onTap: () => widget.onRemove(tag.name),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('#$label', style: Theme.of(context).textTheme.labelMedium),
            const SizedBox(width: 5),
            Icon(
              Icons.close_rounded,
              size: 14,
              color: LinkVaultThemeTokens.secondaryInk(context),
            ),
          ],
        ),
      ),
    );
  }
}
