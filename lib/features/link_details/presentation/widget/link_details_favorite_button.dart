import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';

/// The heart beside the title, like Spotify's like button: an outline,
/// filled in the accent once the link is a favourite.
class LinkDetailsFavoriteButton extends StatelessWidget {
  const LinkDetailsFavoriteButton({
    super.key,
    required this.active,
    required this.onPressed,
  });

  final bool active;
  final VoidCallback onPressed;

  static const size = 44.0;

  @override
  Widget build(BuildContext context) {
    final text = linkVaultLocalizationsOf(context);
    return Tooltip(
      message: active ? text.removeFavorite : text.markAsFavorite,
      child: Semantics(
        button: true,
        selected: active,
        child: Material(
          type: MaterialType.transparency,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: const ValueKey('link-details-action-favourite'),
            onTap: onPressed,
            child: SizedBox.square(
              dimension: size,
              child: Icon(
                active ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                size: 24,
                color: active
                    ? LinkVaultThemeTokens.primary(context)
                    : LinkVaultThemeTokens.ink(context),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
