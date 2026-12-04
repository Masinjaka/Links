import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';

/// Cover-fitted network image decoded at display size (not full resolution)
/// with a quiet icon fallback while loading or when missing.
class NetworkCoverImage extends StatelessWidget {
  const NetworkCoverImage({
    super.key,
    required this.url,
    this.fallbackIcon = Icons.public_rounded,
    this.fallback,
  });

  final String? url;
  final IconData fallbackIcon;

  /// Shown while loading or when there is no picture; replaces the icon.
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    final value = url?.trim();
    final fallback =
        this.fallback ??
        ColoredBox(
          color: LinkVaultThemeTokens.background(context),
          child: Center(
            child: Icon(
              fallbackIcon,
              size: 34,
              color: LinkVaultThemeTokens.secondaryInk(context, alpha: .5),
            ),
          ),
        );
    if (value == null || value.isEmpty) return fallback;
    return LayoutBuilder(
      builder: (context, constraints) {
        final ratio = MediaQuery.devicePixelRatioOf(context);
        final width = constraints.maxWidth.isFinite
            ? (constraints.maxWidth * ratio).round()
            : null;
        return CachedNetworkImage(
          imageUrl: value,
          fit: BoxFit.cover,
          memCacheWidth: width,
          fadeInDuration: const Duration(milliseconds: 120),
          placeholder: (_, _) => fallback,
          errorWidget: (_, _, _) => fallback,
        );
      },
    );
  }
}
