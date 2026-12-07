import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The details sheet's video (or picture), framed like the feed card's
/// picture: an inset card with rounded corners rather than an edge-to-edge
/// band, in the media's own proportions ([aspectRatio], width over height).
/// It spans the width it is given, unless that would take more than
/// [maxHeightFactor] of the screen.
class LinkDetailsVideoCard extends StatelessWidget {
  const LinkDetailsVideoCard({
    super.key,
    required this.aspectRatio,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 24),
    this.cornerRadius = radius,
  });

  final double aspectRatio;
  final Widget child;
  final EdgeInsets padding;
  final double cornerRadius;

  static const radius = 20.0;
  static const maxHeightFactor = .75;

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * maxHeightFactor;
    return Padding(
      padding: padding,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = math.min(constraints.maxWidth, maxHeight * aspectRatio);
          return Center(
            child: SizedBox(
              key: const Key('link-details-video-card'),
              width: width,
              height: width / aspectRatio,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(cornerRadius),
                child: ColoredBox(color: Colors.black, child: child),
              ),
            ),
          );
        },
      ),
    );
  }
}
