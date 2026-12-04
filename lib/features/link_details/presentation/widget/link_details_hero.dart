import 'package:flutter/material.dart';

import 'package:linkvault/core/video/video_source.dart';
import 'package:linkvault/features/feed/presentation/widgets/link_card_display_formatters.dart';
import 'package:linkvault/features/feed/presentation/widgets/link_cover_fallback.dart';
import 'package:linkvault/features/feed/repository/link_entities.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_hero_media.dart';
import 'package:linkvault/shared/presentation/widgets/network_cover_image.dart';
import 'package:linkvault/shared/presentation/widgets/overlay_circle_button.dart';

/// Top of the details sheet, like the top of the saved page: its picture
/// edge to edge, melting into the sheet's colour, or its video (16:9),
/// playing (below the sheet's grab strip, so the player's own controls
/// stay reachable). Without either, a short band with the site's initial
/// and domain. The full page adds a back button top left.
class LinkDetailsHero extends StatelessWidget {
  const LinkDetailsHero({
    super.key,
    required this.link,
    required this.onOpenExternally,
    this.onBack,
  });

  final LinkWithTags link;
  final VoidCallback onOpenExternally;
  final VoidCallback? onBack;

  /// Picture proportions (taller than video, like a page's share image).
  static const pictureAspectRatio = 16 / 10;
  static const bandHeight = 150.0;

  @override
  Widget build(BuildContext context) {
    final item = link.link;
    final video = VideoSource.resolve(
      item.url,
      advertised: link.preview?.videoUrl,
    );
    final imageUrl = linkPreviewImageUrl(link)?.trim() ?? '';
    final fallback = LinkCoverFallback(
      domain: item.domain,
      iconUrl: item.faviconUrl,
    );
    final top = onBack == null ? 0.0 : MediaQuery.paddingOf(context).top;
    // Pictures (and the band without one) melt into the sheet's colour.
    final picture = ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (bounds) => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.white, Colors.white, Colors.transparent],
        stops: [0, .62, 1],
      ).createShader(bounds),
      child: imageUrl.isEmpty
          ? fallback
          : NetworkCoverImage(url: imageUrl, fallback: fallback),
    );
    final media = LinkDetailsHeroMedia(
      picture: picture,
      video: video,
      onOpenExternally: onOpenExternally,
    );
    return Stack(
      children: [
        if (video != null)
          Padding(
            padding: EdgeInsets.only(top: onBack == null ? 24 : top),
            child: AspectRatio(aspectRatio: 16 / 9, child: media),
          )
        else if (imageUrl.isEmpty)
          SizedBox(
            width: double.infinity,
            height: bandHeight + top,
            child: media,
          )
        else
          AspectRatio(aspectRatio: pictureAspectRatio, child: media),
        if (onBack != null)
          Positioned(
            top: top + 12,
            left: 16,
            child: OverlayCircleButton(
              key: const Key('link-details-close'),
              icon: Icons.arrow_back_rounded,
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: onBack,
            ),
          ),
      ],
    );
  }
}
