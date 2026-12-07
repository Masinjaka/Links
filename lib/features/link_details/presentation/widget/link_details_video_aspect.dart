import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'package:linkvault/core/video/video_source.dart';

/// Builds with the proportions [video] is shown in (width over height).
/// Facebook, TikTok and X pictures are a frame of the video, so theirs are
/// the video's: they are read from the picture (decoded tiny, from the image
/// cache), so upright, square and wide videos all fit their card. Others,
/// and until the picture is read, go by the link: 9:16 when upright, else
/// 16:9.
class LinkDetailsVideoAspect extends StatefulWidget {
  const LinkDetailsVideoAspect({
    super.key,
    required this.video,
    required this.pictureUrl,
    required this.builder,
  });

  final VideoSource video;
  final String pictureUrl;
  final Widget Function(BuildContext context, double aspectRatio) builder;

  static const tallest = 9 / 16;
  static const widest = 16 / 9;

  /// Decoded size the proportions are read at.
  static const _probe = 96;

  @override
  State<LinkDetailsVideoAspect> createState() => _LinkDetailsVideoAspectState();
}

class _LinkDetailsVideoAspectState extends State<LinkDetailsVideoAspect> {
  ImageStream? _stream;
  late final _listener = ImageStreamListener(_onPicture, onError: _onError);
  double? _measured;

  bool get _framesVideo => switch (widget.video.kind) {
    VideoSourceKind.facebook ||
    VideoSourceKind.tiktok ||
    VideoSourceKind.x => true,
    _ => false,
  };

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_stream != null || !_framesVideo || widget.pictureUrl.isEmpty) return;
    final picture = ResizeImage(
      CachedNetworkImageProvider(widget.pictureUrl),
      width: LinkDetailsVideoAspect._probe,
      height: LinkDetailsVideoAspect._probe,
      policy: ResizeImagePolicy.fit,
    );
    _stream = picture.resolve(createLocalImageConfiguration(context))
      ..addListener(_listener);
  }

  void _onPicture(ImageInfo info, bool _) {
    final image = info.image;
    final ratio = image.height > 0 ? image.width / image.height : null;
    info.dispose();
    _stopListening();
    if (ratio == null || !mounted) return;
    setState(() {
      _measured = ratio.clamp(
        LinkDetailsVideoAspect.tallest,
        LinkDetailsVideoAspect.widest,
      );
    });
  }

  void _onError(Object _, StackTrace? _) => _stopListening();

  void _stopListening() => _stream?.removeListener(_listener);

  @override
  void dispose() {
    _stopListening();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final guess = widget.video.portrait
        ? LinkDetailsVideoAspect.tallest
        : LinkDetailsVideoAspect.widest;
    return widget.builder(context, _measured ?? guess);
  }
}
