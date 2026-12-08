import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_item_scope.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_item_state.dart';

/// Surface of a focus card, following the scroll: frosted glass the
/// backdrop shows through, tinted with the card's picture colour as it
/// opens, lit by the focused card's colour right under it, and narrower and
/// fainter on receding edge pills. A plain rounded fill: no clip, no
/// offscreen layer, and the [child] (the card's content) is never rebuilt.
class FocusCardFrame extends StatelessWidget {
  const FocusCardFrame({
    super.key,
    required this.state,
    required this.selected,
    required this.child,
  });

  /// Used outside a focus carousel; inside, the live state is followed.
  final FocusItemState state;
  final bool selected;
  final Widget child;

  /// How much of a receding pill is still drawn.
  static double fadeOf(FocusItemState state) => 1 - .5 * state.shrink;

  @override
  Widget build(BuildContext context) {
    final state = FocusItemScope.of(context, this.state);
    final t = state.focus.clamp(0.0, 1.0);
    final fade = fadeOf(state);
    final ink = LinkVaultThemeTokens.ink(context);
    final glass = ink.withValues(alpha: .08);
    final accent = state.accent;
    final tint = accent == null
        ? LinkVaultThemeTokens.primary(context).withValues(alpha: .07 * t)
        : accent.withValues(alpha: .2 * t);
    var fill = Color.alphaBlend(tint, glass);
    final reflected = state.reflectionColor;
    if (reflected != null && state.reflection > 0 && t < .5) {
      final strength = (state.reflection * (1 - 2 * t)).clamp(0.0, 1.0);
      fill = Color.alphaBlend(
        reflected.withValues(alpha: .18 * strength),
        fill,
      );
    }
    final radius = BorderRadius.circular(lerpDouble(29, 26, t)!);
    return FractionallySizedBox(
      widthFactor: 1 - .1 * state.shrink,
      child: DecoratedBox(
        key: const Key('focus-card-surface'),
        decoration: BoxDecoration(
          color: fill.withValues(alpha: fill.a * fade),
          borderRadius: radius,
        ),
        position: DecorationPosition.background,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            border: selected
                ? Border.all(
                    color: ink.withValues(alpha: ink.a * fade),
                    width: 2.5,
                  )
                : null,
          ),
          position: DecorationPosition.foreground,
          child: child,
        ),
      ),
    );
  }
}
