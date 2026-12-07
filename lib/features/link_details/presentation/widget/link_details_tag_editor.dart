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
  static const _height = 28.0;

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
    final small = textTheme.labelMedium;
    final secondary = LinkVaultThemeTokens.secondaryInk(context);
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final tag in widget.tags) _chip(context, tag),
        FrostedPill(
          key: const Key('link-details-add-tag'),
          height: _height,
          strength: .56,
          padding: const EdgeInsets.fromLTRB(8, 0, 11, 0),
          onTap: () => _pick(saved),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              Icon(Icons.add_rounded, size: 14, color: secondary),
              Text(strings.addTags, style: small?.copyWith(color: secondary)),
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
        height: _height,
        strength: 1.25,
        padding: const EdgeInsets.fromLTRB(11, 0, 8, 0),
        onTap: () => widget.onRemove(tag.name),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            Text('#$label', style: Theme.of(context).textTheme.labelMedium),
            Icon(
              Icons.close_rounded,
              size: 12,
              color: LinkVaultThemeTokens.secondaryInk(context, alpha: .6),
            ),
          ],
        ),
      ),
    );
  }
}
