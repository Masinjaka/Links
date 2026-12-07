import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_text_theme.dart';
import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/features/link_details/presentation/widget/page_scrolled_text.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/widgets/inline_edit_field.dart';

/// The link's title in the calm headline face (Nunito Sans 600 at
/// [fontSize]), edited in place: it saves on submit or when focus leaves.
/// Past [maxLines] the rest is hidden until it is edited.
class LinkDetailsTitleField extends StatelessWidget {
  const LinkDetailsTitleField({
    super.key,
    required this.title,
    required this.onSave,
    this.fontSize = 18,
    this.maxLines = 5,
  });

  final String title;
  final Future<void> Function(String title) onSave;
  final double fontSize;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return PageScrolledText(
      child: InlineEditField(
        fieldKey: const Key('link-details-title-field'),
        value: title,
        semanticLabel: linkVaultLocalizationsOf(context).linkTitleLabel,
        onSave: onSave,
        maxLines: maxLines,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          fontFamily: linkVaultTitleFamily,
          color: LinkVaultThemeTokens.ink(context),
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
          height: 1.3,
        ),
      ),
    );
  }
}
