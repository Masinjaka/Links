import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/features/collections/presentation/widget/collection_icon_catalog.dart';
import 'package:linkvault/shared/presentation/widgets/network_cover_image.dart';

/// Cover art for a collection: its links' previews as a mosaic (one large,
/// up to two stacked), or the collection icon when it has no pictures.
class CollectionMosaic extends StatelessWidget {
  const CollectionMosaic({
    super.key,
    required this.iconKey,
    required this.imageUrls,
  });

  final String iconKey;
  final List<String?> imageUrls;

  @override
  Widget build(BuildContext context) {
    final urls = imageUrls
        .whereType<String>()
        .where((url) => url.trim().isNotEmpty)
        .take(3)
        .toList();
    if (urls.isEmpty) return _icon(context);
    if (urls.length == 1) return NetworkCoverImage(url: urls.first);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(flex: 2, child: NetworkCoverImage(url: urls.first)),
        const SizedBox(width: 3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var index = 1; index < urls.length; index++) ...[
                if (index > 1) const SizedBox(height: 3),
                Expanded(child: NetworkCoverImage(url: urls[index])),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _icon(BuildContext context) {
    return ColoredBox(
      color: LinkVaultThemeTokens.background(context),
      child: Center(
        child: Icon(
          collectionIconForKey(iconKey),
          size: 54,
          color: LinkVaultThemeTokens.secondaryInk(context, alpha: .55),
        ),
      ),
    );
  }
}
