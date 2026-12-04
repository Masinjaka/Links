import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:linkvault/core/video/video_source.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/widgets/overlay_circle_button.dart';
import 'package:linkvault/shared/presentation/widgets/video/embedded_video_view.dart';
import 'package:linkvault/shared/presentation/widgets/video/file_video_view.dart';

/// The hero's picture, or its video: a video starts by itself, muted, once
/// the sheet has finished opening (no autoplay with reduced motion, where
/// a play button starts it with sound). A file that can't play here falls
/// back to the picture, whose play button then opens the page.
class LinkDetailsHeroMedia extends StatefulWidget {
  const LinkDetailsHeroMedia({
    super.key,
    required this.picture,
    required this.video,
    required this.onOpenExternally,
  });

  final Widget picture;
  final VideoSource? video;
  final VoidCallback onOpenExternally;

  @override
  State<LinkDetailsHeroMedia> createState() => _LinkDetailsHeroMediaState();
}

class _LinkDetailsHeroMediaState extends State<LinkDetailsHeroMedia> {
  var _playing = false;
  var _muted = true;
  var _failed = false;
  Animation<double>? _route;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_route != null || _playing || widget.video == null || kIsWeb) return;
    if (MediaQuery.disableAnimationsOf(context)) return;
    final route = ModalRoute.of(context)?.animation;
    if (route == null || route.isCompleted) {
      _playing = true;
      return;
    }
    _route = route..addStatusListener(_onRouteStatus);
  }

  void _onRouteStatus(AnimationStatus status) {
    if (!status.isCompleted) return;
    _detachRoute();
    if (mounted) setState(() => _playing = true);
  }

  void _detachRoute() {
    _route?.removeStatusListener(_onRouteStatus);
  }

  @override
  void dispose() {
    _detachRoute();
    super.dispose();
  }

  void _play() {
    // Embeds need a native web view; elsewhere the provider page opens.
    if (kIsWeb || _failed) return widget.onOpenExternally();
    setState(() {
      _playing = true;
      _muted = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final video = widget.video;
    if (video != null && _playing && !_failed) {
      return video.kind == VideoSourceKind.file
          ? FileVideoView(
              key: ValueKey(_muted),
              url: video.playerUri,
              muted: _muted,
              placeholder: widget.picture,
              onError: () => setState(() => _failed = true),
            )
          : EmbeddedVideoView(
              key: ValueKey(_muted),
              source: video,
              muted: _muted,
              placeholder: widget.picture,
            );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.picture,
        if (video != null)
          Center(
            child: OverlayCircleButton(
              key: const Key('link-details-play'),
              icon: Icons.play_arrow_rounded,
              tooltip: linkVaultLocalizationsOf(context).playVideo,
              size: 64,
              onPressed: _play,
            ),
          ),
      ],
    );
  }
}
