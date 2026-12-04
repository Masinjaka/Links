import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';

/// Stand-in cover for links without a picture (or while it loads): the
/// site's icon and domain on a soft tint of the app's accent, so focused
/// cards never show an empty white box.
class LinkCoverFallback extends StatelessWidget {
  const LinkCoverFallback({super.key, required this.domain, this.iconUrl});

  final String domain;
  final String? iconUrl;

  @override
  Widget build(BuildContext context) {
    final primary = LinkVaultThemeTokens.primary(context);
    final secondary = LinkVaultThemeTokens.secondaryInk(context);
    final label = domain.replaceFirst(RegExp(r'^www\.'), '');
    final icon = iconUrl?.trim() ?? '';
    final initial = Text(
      label.isEmpty ? '?' : label.characters.first.toUpperCase(),
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
        color: primary,
        fontWeight: FontWeight.w800,
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            primary.withValues(alpha: .06),
            primary.withValues(alpha: .16),
          ],
        ),
      ),
      // Covers shrink with collapsing carousel cards, so the badge scales
      // down to the space it has instead of overflowing.
      child: LayoutBuilder(
        builder: (context, box) => Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: box.hasBoundedWidth ? box.maxWidth : double.infinity,
              ),
              child: _badge(context, icon, initial, label, secondary),
            ),
          ),
        ),
      ),
    );
  }

  Widget _badge(
    BuildContext context,
    String icon,
    Widget initial,
    String label,
    Color secondary,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 56,
          height: 56,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: LinkVaultThemeTokens.surface(context),
            shape: BoxShape.circle,
          ),
          child: icon.isEmpty
              ? initial
              : CachedNetworkImage(
                  imageUrl: icon,
                  width: 30,
                  height: 30,
                  memCacheWidth: 96,
                  fadeInDuration: Duration.zero,
                  placeholder: (_, _) => initial,
                  errorWidget: (_, _, _) => initial,
                ),
        ),
        if (label.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(color: secondary),
          ),
        ],
      ],
    );
  }
}
