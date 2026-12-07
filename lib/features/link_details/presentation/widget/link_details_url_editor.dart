import 'package:flutter/material.dart';

import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/widgets/inline_edit_field.dart';

/// The link's address, edited in place of its domain: it saves when the
/// keyboard is submitted or focus leaves, then calls [onDone] so the
/// domain shows again.
class LinkDetailsUrlEditor extends StatelessWidget {
  const LinkDetailsUrlEditor({
    super.key,
    required this.url,
    required this.onSave,
    required this.onDone,
    this.style,
    this.maxLines = 2,
  });

  final String url;
  final Future<void> Function(String url) onSave;
  final VoidCallback onDone;
  final TextStyle? style;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return InlineEditField(
      fieldKey: const Key('link-details-url-field'),
      value: url,
      semanticLabel: linkVaultLocalizationsOf(context).linkUrlLabel,
      onSave: onSave,
      autofocus: true,
      maxLines: maxLines,
      keyboardType: TextInputType.url,
      onDone: onDone,
      style: style,
    );
  }
}
