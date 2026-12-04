import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';

/// The collection's name, typed straight onto its cover card.
class CollectionNameField extends StatelessWidget {
  const CollectionNameField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.headlineMedium?.copyWith(
      color: LinkVaultThemeTokens.ink(context),
    );
    return TextField(
      key: const Key('collection-name-field'),
      controller: controller,
      textAlign: TextAlign.center,
      textCapitalization: TextCapitalization.sentences,
      textInputAction: TextInputAction.done,
      cursorColor: LinkVaultThemeTokens.primary(context),
      onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
      style: style,
      decoration: InputDecoration(
        hintText: linkVaultLocalizationsOf(context).nameYourCollection,
        hintStyle: style?.copyWith(
          color: LinkVaultThemeTokens.secondaryInk(context, alpha: .55),
        ),
        isCollapsed: true,
        border: InputBorder.none,
      ),
    );
  }
}
