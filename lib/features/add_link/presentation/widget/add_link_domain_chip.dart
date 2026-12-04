import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/features/add_link/domain/link_host.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/widgets/frosted_pill.dart';

/// A resolved address as a small chip: the site's icon (or a swatch of the
/// picture's colour), its domain and an edit hint. Tapping it edits the
/// address.
class AddLinkDomainChip extends StatelessWidget {
  const AddLinkDomainChip({
    super.key,
    required this.url,
    required this.onTap,
    this.iconUrl,
    this.accent,
  });

  final String url;
  final VoidCallback onTap;
  final String? iconUrl;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final secondary = LinkVaultThemeTokens.secondaryInk(context);
    return FrostedPill(
      height: 36,
      strength: 1.5,
      padding: const EdgeInsets.fromLTRB(10, 0, 12, 0),
      tooltip: linkVaultLocalizationsOf(context).editLinkAddress,
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _badge(context),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              linkHostOf(url),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          const SizedBox(width: 6),
          Icon(Icons.edit_rounded, size: 15, color: secondary),
        ],
      ),
    );
  }

  Widget _badge(BuildContext context) {
    final swatch = DecoratedBox(
      decoration: BoxDecoration(
        color:
            accent ?? LinkVaultThemeTokens.ink(context).withValues(alpha: .25),
        borderRadius: BorderRadius.circular(5),
      ),
    );
    final icon = iconUrl?.trim() ?? '';
    return ClipRRect(
      borderRadius: BorderRadius.circular(5),
      child: SizedBox.square(
        dimension: 16,
        child: icon.isEmpty
            ? swatch
            : CachedNetworkImage(
                imageUrl: icon,
                memCacheWidth: 48,
                fit: BoxFit.cover,
                placeholder: (_, _) => swatch,
                errorWidget: (_, _, _) => swatch,
              ),
      ),
    );
  }
}
