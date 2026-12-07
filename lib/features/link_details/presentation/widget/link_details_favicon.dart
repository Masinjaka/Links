import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// The site's icon, small and rounded, before its domain; a tile of
/// [color] while it loads or when the site has none.
class LinkDetailsFavicon extends StatelessWidget {
  const LinkDetailsFavicon({
    super.key,
    required this.url,
    required this.color,
    this.size = 14,
    this.radius = 4,
  });

  final String? url;
  final Color color;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final fill = DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: .35),
        borderRadius: BorderRadius.circular(radius),
      ),
    );
    final icon = url?.trim() ?? '';
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox.square(
        dimension: size,
        child: icon.isEmpty
            ? fill
            : CachedNetworkImage(
                imageUrl: icon,
                memCacheWidth: (size * 3).round(),
                fit: BoxFit.cover,
                placeholder: (_, _) => fill,
                errorWidget: (_, _, _) => fill,
              ),
      ),
    );
  }
}
