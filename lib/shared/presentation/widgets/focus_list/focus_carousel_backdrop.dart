import 'package:flutter/material.dart';

/// Atmosphere behind and around the focus carousel: a soft shade of the
/// focused card's colour at the top and bottom, and the list itself fading
/// out towards both edges.
class FocusCarouselBackdrop extends StatelessWidget {
  const FocusCarouselBackdrop({
    super.key,
    required this.color,
    required this.obscuredBottom,
    required this.child,
    this.bleed = 24,
  });

  /// Focused card colour; null shows no shade.
  final Color? color;

  /// Height covered by floating chrome at the bottom.
  final double obscuredBottom;

  /// How far the shade reaches past the sides (into the page padding).
  final double bleed;
  final Widget child;

  static const _fade = 36.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final height = constraints.maxHeight;
        final fadeEnd = ((height - obscuredBottom * .6) / height).clamp(
          .5,
          1.0,
        );
        final fadeStart = (fadeEnd - _fade / height).clamp(.5, 1.0);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: -bleed,
              right: -bleed,
              top: 0,
              bottom: 0,
              child: IgnorePointer(
                child: TweenAnimationBuilder<Color?>(
                  tween: ColorTween(end: color ?? Colors.transparent),
                  duration: const Duration(milliseconds: 450),
                  curve: Curves.easeOut,
                  builder: (context, shade, _) => _Shade(shade),
                ),
              ),
            ),
            ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (bounds) => LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: const [
                  Colors.transparent,
                  Colors.black,
                  Colors.black,
                  Colors.transparent,
                ],
                stops: [0, (_fade / height).clamp(0, .5), fadeStart, fadeEnd],
              ).createShader(bounds),
              child: child,
            ),
          ],
        );
      },
    );
  }
}

class _Shade extends StatelessWidget {
  const _Shade(this.color);

  final Color? color;

  @override
  Widget build(BuildContext context) {
    final shade = color ?? Colors.transparent;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          // Rises softly from the top edge (no hard line under the page
          // header), clears around the focused card, deepens at the bottom.
          colors: [
            shade.withValues(alpha: 0),
            shade.withValues(alpha: shade.a * .14),
            shade.withValues(alpha: 0),
            shade.withValues(alpha: 0),
            shade.withValues(alpha: shade.a * .24),
          ],
          stops: const [0, .1, .3, .62, 1],
        ),
      ),
    );
  }
}
