import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/features/add_link/presentation/widget/add_link_tags_sheet.dart';
import 'package:linkvault/features/feed/presentation/widgets/link_tag_pill.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/widgets/frosted_pill.dart';

/// The link's tags in a small frosted pill: "Add tags" until some are
/// chosen, then the first of them. Opens the tag picker.
class AddLinkTagsPill extends StatelessWidget {
  const AddLinkTagsPill({
    super.key,
    required this.availableTags,
    required this.selectedTags,
    required this.controller,
    required this.onAdd,
    required this.onToggle,
  });

  final List<String> availableTags;
  final Set<String> selectedTags;
  final TextEditingController controller;
  final ValueChanged<String> onAdd;
  final ValueChanged<String> onToggle;

  static const _shown = 2;

  @override
  Widget build(BuildContext context) {
    final strings = linkVaultLocalizationsOf(context);
    final secondary = LinkVaultThemeTokens.secondaryInk(context);
    final empty = selectedTags.isEmpty;
    final hidden = selectedTags.length - _shown;
    return FrostedPill(
      key: const Key('add-link-new-tag-button'),
      strength: .75,
      padding: EdgeInsets.fromLTRB(empty ? 12 : 10, 0, empty ? 12 : 8, 0),
      onTap: () => showAddLinkTagsSheet(
        context: context,
        availableTags: availableTags,
        selectedTags: selectedTags,
        controller: controller,
        onAdd: onAdd,
        onToggle: onToggle,
      ),
      child: empty
          ? Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.tag_rounded, size: 18),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    strings.addTags,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
              ],
            )
          : Row(
              children: [
                for (final tag in selectedTags.take(_shown)) ...[
                  Flexible(child: LinkTagPill(label: tag)),
                  const SizedBox(width: 6),
                ],
                if (hidden > 0)
                  Text(
                    '+$hidden',
                    style: Theme.of(
                      context,
                    ).textTheme.labelMedium?.copyWith(color: secondary),
                  ),
                const Spacer(),
                Icon(Icons.add_rounded, size: 18, color: secondary),
              ],
            ),
    );
  }
}
