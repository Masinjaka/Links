import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';

class LinkPreviewThumbnail extends StatelessWidget {
  const LinkPreviewThumbnail({super.key, this.imageUrl});

  static const size = 100.0;

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl?.trim();
    // Decode near display size, keeping the source's proportions: a 2x box
    // with the fit policy leaves both sides at least [size] for most images,
    // and cover then crops instead of stretching.
    final pixels = (size * 2 * MediaQuery.devicePixelRatioOf(context)).round();

    return Container(
      key: const Key('link-preview-thumbnail'),
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: LinkVaultThemeTokens.background(context),
        borderRadius: BorderRadius.circular(18),
      ),
      child: url == null || url.isEmpty
          ? _fallback(context)
          : Image(
              image: ResizeImage(
                CachedNetworkImageProvider(url),
                width: pixels,
                height: pixels,
                policy: ResizeImagePolicy.fit,
              ),
              fit: BoxFit.cover,
              width: size,
              height: size,
              gaplessPlayback: true,
              frameBuilder: (context, child, frame, sync) => sync
                  ? child
                  : AnimatedSwitcher(
                      duration: const Duration(milliseconds: 120),
                      child: frame == null ? _fallback(context) : child,
                    ),
              errorBuilder: (context, _, _) => _fallback(context),
            ),
    );
  }

  Widget _fallback(BuildContext context) {
    return Icon(
      Icons.public_rounded,
      color: LinkVaultThemeTokens.secondaryInk(context),
      size: 30,
    );
  }
}
