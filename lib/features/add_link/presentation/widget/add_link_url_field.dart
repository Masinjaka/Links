import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/shared/presentation/widgets/library_pill_text_field.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';

class AddLinkUrlField extends StatelessWidget {
  const AddLinkUrlField({
    super.key,
    required this.controller,
    required this.onChanged,
    this.focusNode,
    this.errorText,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final FocusNode? focusNode;

  /// Shown under the field while the link can't be saved.
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final field = LibraryPillTextField(
      controller: controller,
      fieldKey: const Key('add-link-url-text-field'),
      focusNode: focusNode,
      // Frosted, so the sheet's colour shows through.
      color: LinkVaultThemeTokens.ink(context).withValues(alpha: .08),
      leading: Icons.link_rounded,
      hintText: linkVaultLocalizationsOf(context).pasteOrTypeLink,
      height: 52,
      onChanged: onChanged,
      keyboardType: TextInputType.url,
      textInputAction: TextInputAction.done,
      autocorrect: false,
      enableSuggestions: false,
    );
    final error = errorText;
    if (error == null) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        field,
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: Text(
            error,
            key: const Key('add-link-url-error'),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.error,
            ),
          ),
        ),
      ],
    );
  }
}
