import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';

/// Cover-fitted network image decoded at display size (not full resolution)
/// with a quiet icon fallback while loading or when missing.
class NetworkCoverImage extends StatefulWidget {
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
  State<NetworkCoverImage> createState() => _NetworkCoverImageState();
}

class _NetworkCoverImageState extends State<NetworkCoverImage> {
  /// The image as last built, and the decode width it was built for. A card
  /// opening in a focus list changes the image's height on every frame;
  /// only a new width needs a new image.
  Widget? _image;
  int? _width;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _image = null;
  }

  @override
  void didUpdateWidget(NetworkCoverImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    _image = null;
  }

  @override
  Widget build(BuildContext context) {
    final value = widget.url?.trim();
    final fallback =
        widget.fallback ??
        ColoredBox(
          color: LinkVaultThemeTokens.background(context),
          child: Center(
            child: Icon(
              widget.fallbackIcon,
              size: 34,
              color: LinkVaultThemeTokens.secondaryInk(context, alpha: .5),
            ),
          ),
        );
    if (value == null || value.isEmpty) return fallback;
    final ratio = MediaQuery.devicePixelRatioOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? (constraints.maxWidth * ratio).round()
            : null;
        final image = _image;
        if (image != null && width == _width) return image;
        _width = width;
        return _image = CachedNetworkImage(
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
