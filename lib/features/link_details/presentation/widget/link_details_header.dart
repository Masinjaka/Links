import 'package:flutter/material.dart';

import 'package:linkvault/core/video/video_source.dart';
import 'package:linkvault/features/feed/presentation/widgets/link_card_display_formatters.dart';
import 'package:linkvault/features/feed/presentation/widgets/link_cover_fallback.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_header_info.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_hero_media.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_reel_header.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_stacked_header.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_video_aspect.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_video_card.dart';
import 'package:linkvault/shared/presentation/widgets/network_cover_image.dart';
import 'package:linkvault/shared/presentation/widgets/overlay_circle_button.dart';

/// Top of the details sheet. Wide videos and pictures sit in a rounded card
/// across the sheet, with the title and actions under them; upright videos
/// sit beside them instead, or large above them ([LinkDetailsReelHeader]),
/// so the whole video stays in view. Media start below the sheet's grab strip; without a
/// picture, a short band with the site's initial melts into the sheet. The
/// full page adds a back button top left.
class LinkDetailsHeader extends StatefulWidget {
  const LinkDetailsHeader({super.key, required this.info, this.onBack});

  final LinkDetailsHeaderInfo info;
  final VoidCallback? onBack;

  /// Picture proportions (taller than video, like a page's share image).
  static const pictureAspectRatio = 16 / 10;
  static const bandHeight = 150.0;

  @override
  State<LinkDetailsHeader> createState() => _LinkDetailsHeaderState();
}

class _LinkDetailsHeaderState extends State<LinkDetailsHeader> {
  /// Keeps the player (and what it has played) when the video's measured
  /// proportions move it from one layout to the other.
  final _media = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final info = widget.info;
    final item = info.link.link;
    final imageUrl = linkPreviewImageUrl(info.link)?.trim() ?? '';
    final video = VideoSource.resolve(
      item.url,
      advertised: info.link.preview?.videoUrl,
      canonical: item.canonicalUrl,
      picture: imageUrl,
    );
    final fallback = LinkCoverFallback(
      domain: item.domain,
      iconUrl: item.faviconUrl,
    );
    final cover = imageUrl.isEmpty
        ? fallback
        : NetworkCoverImage(url: imageUrl, fallback: fallback);
    final onBack = widget.onBack;
    final top = onBack == null ? 0.0 : MediaQuery.paddingOf(context).top;
    // Clear of the grab strip, or of the full page's back button.
    final inset = EdgeInsets.only(top: onBack == null ? 24 : top + 64);
    final Widget header;
    if (video != null) {
      header = Padding(
        padding: inset,
        child: LinkDetailsVideoAspect(
          video: video,
          pictureUrl: imageUrl,
          builder: (context, aspectRatio) {
            final media = LinkDetailsHeroMedia(
              key: _media,
              picture: cover,
              video: video,
              onOpenExternally: info.onOpen,
            );
            if (aspectRatio < 1) {
              return LinkDetailsReelHeader(
                aspectRatio: aspectRatio,
                media: media,
                info: info,
              );
            }
            return LinkDetailsStackedHeader(
              info: info,
              media: LinkDetailsVideoCard(
                aspectRatio: aspectRatio,
                child: media,
              ),
            );
          },
        ),
      );
    } else if (imageUrl.isNotEmpty) {
      header = Padding(
        padding: inset,
        child: LinkDetailsStackedHeader(
          info: info,
          media: LinkDetailsVideoCard(
            aspectRatio: LinkDetailsHeader.pictureAspectRatio,
            child: cover,
          ),
        ),
      );
    } else {
      header = LinkDetailsStackedHeader(
        info: info,
        media: SizedBox(
          height: LinkDetailsHeader.bandHeight + top,
          child: ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (bounds) => const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.white, Colors.white, Colors.transparent],
              stops: [0, .62, 1],
            ).createShader(bounds),
            child: fallback,
          ),
        ),
      );
    }
    if (onBack == null) return header;
    return Stack(
      children: [
        header,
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
