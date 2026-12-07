import 'package:flutter/material.dart';

import 'package:linkvault/features/link_details/presentation/widget/link_details_header_info.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_reel_column.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_video_card.dart';

/// The details sheet's top for upright videos (reels, shorts): the video on
/// the left, 200 wide on a 412-wide phone, with the site, title, collection
/// and actions in a column beside it. The whole video stays in view next to
/// everything about it, and the row is at least as tall as the video.
class LinkDetailsReelLayout extends StatelessWidget {
  const LinkDetailsReelLayout({
    super.key,
    required this.aspectRatio,
    required this.media,
    required this.info,
  });

  /// Width over height; below 1 (taller than wide).
  final double aspectRatio;
  final Widget media;
  final LinkDetailsHeaderInfo info;

  static const sidePadding = 16.0;
  static const gap = 16.0;

  /// The video's share of the row's width (200 of 364 on a Pixel 7 Pro).
  static const videoShare = 200 / 364;
  static const cornerRadius = 18.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final row = box.maxWidth - sidePadding * 2 - gap;
        final width = (row * videoShare).floorToDouble();
        final height = width / aspectRatio;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: sidePadding),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: gap,
            children: [
              SizedBox(
                width: width,
                height: height,
                child: LinkDetailsVideoCard(
                  aspectRatio: aspectRatio,
                  padding: EdgeInsets.zero,
                  cornerRadius: cornerRadius,
                  child: media,
                ),
              ),
              Expanded(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: height),
                  child: LinkDetailsReelColumn(info: info),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
