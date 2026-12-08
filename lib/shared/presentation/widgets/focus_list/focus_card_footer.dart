import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_card_title_scale.dart';

/// Title (and [details] as the card opens) of a focus card. Centred on a
/// pill; on the open card it sits under the media.
class FocusCardFooter extends StatelessWidget {
  const FocusCardFooter({
    super.key,
    required this.title,
    required this.focus,
    required this.shrink,
    required this.fade,
    required this.hasLeading,
    this.details,
  });

  final String title;
  final Widget? details;

  /// 0 (pill) to 1 (open card).
  final double focus;

  /// How far an edge pill has receded (smaller title).
  final double shrink;

  /// Opacity of the title ink, lower on receding pills.
  final double fade;

  /// On a pill the title shares its row with the card's leading overlay.
  final bool hasLeading;

  /// Size the title is laid out at: the open card's.
  static const titleSize = 18.0;

  /// Size the title is shown at, from 16 on a pill to [titleSize] on the
  /// open card, smaller on receding pills.
  static double sizeOf(double focus, double shrink) =>
      lerpDouble(16, titleSize, focus)! * (1 - .22 * shrink);

  @override
  Widget build(BuildContext context) {
    final t = focus;
    final ink = LinkVaultThemeTokens.ink(context);
    final style = Theme.of(context).textTheme.titleMedium?.copyWith(
      color: fade < 1 ? ink.withValues(alpha: ink.a * fade) : ink,
      fontWeight: FontWeight.w800,
      fontSize: titleSize,
      height: 1.2,
    );
    // Sized to its content up to the card's height, the overflow clipped
    // (a full scroll view per card was much heavier to follow the scroll).
    return ClipRect(
      child: OverflowBox(
        alignment: Alignment.topCenter,
        minHeight: 0,
        maxHeight: double.infinity,
        fit: OverflowBoxFit.deferToChild,
        child: Padding(
          // On a pill the title shares its row with the leading overlay, so
          // it keeps clear of it on both sides to stay centred.
          padding: EdgeInsets.symmetric(
            horizontal: hasLeading ? lerpDouble(48, 20, t)! : 20,
          ).copyWith(top: lerpDouble(10, 12, t), bottom: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Laid out once at one size and scaled with the scroll, so
              // its letters never shift as the card folds or recedes.
              FocusCardTitleScale(
                scale: sizeOf(t, shrink) / titleSize,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: t > .5 ? 2 : 1,
                  overflow: TextOverflow.ellipsis,
                  style: style,
                ),
              ),
              if (details != null)
                ClipRect(
                  child: Align(
                    alignment: Alignment.topCenter,
                    heightFactor: t,
                    child: Opacity(
                      opacity: Curves.easeIn.transform(t),
                      child: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: details,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
