import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:linkvault/core/video/video_source.dart';
import 'package:linkvault/features/feed/presentation/widgets/link_card_display_formatters.dart';
import 'package:linkvault/features/feed/presentation/widgets/link_cover_fallback.dart';
import 'package:linkvault/features/feed/repository/link_entities.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/widgets/network_cover_image.dart';
import 'package:linkvault/shared/presentation/widgets/overlay_circle_button.dart';
import 'package:linkvault/shared/presentation/widgets/video/embedded_video_view.dart';
import 'package:linkvault/shared/presentation/widgets/video/file_video_view.dart';

/// The link's picture, or its video once play is tapped, with the options
/// button floating in the top-right corner.
class LinkDetailsMedia extends StatefulWidget {
  const LinkDetailsMedia({
    super.key,
    required this.link,
    required this.onOptions,
    required this.onOpenExternally,
  });

  final LinkWithTags link;
  final VoidCallback onOptions;
  final VoidCallback onOpenExternally;

  @override
  State<LinkDetailsMedia> createState() => _LinkDetailsMediaState();
}

class _LinkDetailsMediaState extends State<LinkDetailsMedia> {
  var _playing = false;

  VideoSource? get _video => VideoSource.resolve(
    widget.link.link.url,
    advertised: widget.link.preview?.videoUrl,
  );

  void _play() {
    // Embeds need a native web view; elsewhere the provider page opens.
    if (kIsWeb) return widget.onOpenExternally();
    setState(() => _playing = true);
  }

  @override
  Widget build(BuildContext context) {
    final text = linkVaultLocalizationsOf(context);
    final video = _video;
    final item = widget.link.link;
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (_playing && video != null)
              video.kind == VideoSourceKind.file
                  ? FileVideoView(
                      url: video.playerUri,
                      onError: () {
                        setState(() => _playing = false);
                        widget.onOpenExternally();
                      },
                    )
                  : EmbeddedVideoView(source: video)
            else ...[
              NetworkCoverImage(
                url: linkPreviewImageUrl(widget.link),
                fallback: LinkCoverFallback(
                  domain: item.domain,
                  iconUrl: item.faviconUrl,
                ),
              ),
              if (video != null)
                Center(
                  child: OverlayCircleButton(
                    key: const Key('link-details-play'),
                    icon: Icons.play_arrow_rounded,
                    tooltip: text.playVideo,
                    size: 64,
                    onPressed: _play,
                  ),
                ),
            ],
            Positioned(
              top: 10,
              right: 10,
              child: OverlayCircleButton(
                key: const Key('link-options-button'),
                icon: Icons.more_horiz_rounded,
                tooltip: text.linkOptions,
                onPressed: widget.onOptions,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
