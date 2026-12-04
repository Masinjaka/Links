import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import 'package:linkvault/app/linkvault_theme.dart';

/// Shimmering placeholder in the shape of the focus carousel: a centred
/// card between pills. Shown while list data loads.
class FocusListSkeleton extends StatelessWidget {
  const FocusListSkeleton({super.key, this.pills = 3});

  final int pills;

  @override
  Widget build(BuildContext context) {
    final surface = LinkVaultThemeTokens.surface(context);
    final background = LinkVaultThemeTokens.background(context);
    return ClipRect(
      child: Semantics(
        label: MaterialLocalizations.of(context).refreshIndicatorSemanticLabel,
        child: Shimmer.fromColors(
          key: const Key('focus-list-skeleton'),
          baseColor: surface,
          highlightColor: Color.lerp(surface, background, .7)!,
          child: OverflowBox(
            alignment: Alignment.topCenter,
            maxHeight: double.infinity,
            child: Column(
              children: [
                const SizedBox(height: 8),
                _block(height: 48, radius: 24, inset: 12),
                const SizedBox(height: 8),
                _block(height: 48, radius: 24),
                const SizedBox(height: 8),
                _block(height: 340, radius: 26),
                for (var index = 0; index < pills; index++) ...[
                  const SizedBox(height: 8),
                  _block(height: 48, radius: 24, inset: index * 8.0),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _block({
    required double height,
    required double radius,
    double inset = 0,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: inset),
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}
