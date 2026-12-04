import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';

/// Background of the add sheets: the page colour, washed from the top with
/// [wash] (the colour of the picture being added) or, while there is none,
/// a soft glow of the accent. The wash eases from one colour to the next,
/// like the list's backdrop.
class SpotlightSurface extends StatelessWidget {
  const SpotlightSurface({
    super.key,
    required this.wash,
    required this.child,
    this.borderRadius = BorderRadius.zero,
  });

  final Color? wash;
  final BorderRadius borderRadius;
  final Widget child;

  static const duration = Duration(milliseconds: 450);

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final picture = wash;
    final top = picture == null
        ? LinkVaultThemeTokens.primary(
            context,
          ).withValues(alpha: dark ? .24 : .1)
        : picture.withValues(alpha: dark ? .5 : .2);
    return Material(
      color: LinkVaultThemeTokens.background(context),
      shape: RoundedRectangleBorder(borderRadius: borderRadius),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: TweenAnimationBuilder<Color?>(
                tween: ColorTween(end: top),
                duration: duration,
                curve: Curves.easeOut,
                builder: (context, color, _) {
                  final shade = color ?? top;
                  return DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          shade,
                          shade.withValues(alpha: shade.a * .45),
                          shade.withValues(alpha: 0),
                        ],
                        stops: const [0, .34, .72],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}
