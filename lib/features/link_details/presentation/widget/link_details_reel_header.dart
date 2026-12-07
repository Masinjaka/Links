import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:linkvault/features/link_details/presentation/widget/link_details_header_info.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_reel_layout.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_stacked_header.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_video_card.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_video_size_button.dart';
import 'package:linkvault/features/link_details/provider/reel_view_provider.dart';

/// The details sheet's top for an upright video, in the view chosen last:
/// beside the title and actions ([LinkDetailsReelLayout]), or large above
/// them with less padding at the sides than the rest of the sheet. A button
/// in the video's top corner switches between the two; [media] is the same
/// player in both, so it keeps playing.
class LinkDetailsReelHeader extends ConsumerWidget {
  const LinkDetailsReelHeader({
    super.key,
    required this.aspectRatio,
    required this.media,
    required this.info,
  });

  /// Width over height; below 1 (taller than wide).
  final double aspectRatio;
  final Widget media;
  final LinkDetailsHeaderInfo info;

  /// Padding at the sides of the large view (the sheet's is 24).
  static const largePadding = 12.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final large = ref.watch(reelViewProvider) == ReelView.large;
    final framed = Stack(
      fit: StackFit.expand,
      children: [
        media,
        PositionedDirectional(
          top: 8,
          end: 8,
          child: LinkDetailsVideoSizeButton(
            large: large,
            onPressed: ref.read(reelViewProvider.notifier).toggle,
          ),
        ),
      ],
    );
    if (!large) {
      return LinkDetailsReelLayout(
        aspectRatio: aspectRatio,
        media: framed,
        info: info,
      );
    }
    return LinkDetailsStackedHeader(
      info: info,
      media: LinkDetailsVideoCard(
        aspectRatio: aspectRatio,
        padding: const EdgeInsets.symmetric(horizontal: largePadding),
        child: framed,
      ),
    );
  }
}
