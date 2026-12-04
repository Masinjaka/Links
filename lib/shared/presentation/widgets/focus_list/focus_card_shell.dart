import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_card_layout_delegate.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_card_reflection.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_item_state.dart';

/// Visual card of a focus list. At focus 0 it is a pill with a centred
/// title; at 1 it shows [media] on top, then the title and [details].
class FocusCardShell extends StatelessWidget {
  const FocusCardShell({
    super.key,
    required this.state,
    required this.title,
    required this.onOpen,
    this.media,
    this.details,
    this.actions,
    this.leading,
    this.selected = false,
    this.openWhenCollapsed = false,
    this.onLongPress,
  });

  /// Where the card is in the carousel and how it is lit.
  final FocusItemState state;

  final String title;
  final Widget? media;
  final Widget? details;

  /// Overlay controls shown on the media when expanded (e.g. pin, favourite).
  final Widget? actions;

  /// Overlay shown at the top-left in every state (e.g. a selection check).
  final Widget? leading;
  final bool selected;

  /// Opens even when collapsed (selection mode), instead of focusing first.
  final bool openWhenCollapsed;
  final VoidCallback? onOpen;
  final VoidCallback? onLongPress;

  static const _mediaStart = .2;
  static const _actionsStart = .6;
  static const _fade = Interval(_mediaStart, 1, curve: Curves.easeIn);
  static const _actionsFade = Interval(_actionsStart, 1);

  @override
  Widget build(BuildContext context) {
    final t = state.focus.clamp(0.0, 1.0);
    final shrink = state.shrink;
    final ink = LinkVaultThemeTokens.ink(context);
    final surface = LinkVaultThemeTokens.surface(context);
    // The focused card takes on its picture's colour (theme accent if none).
    final accent = state.accent;
    final tint = accent == null
        ? LinkVaultThemeTokens.primary(context).withValues(alpha: .07 * t)
        : accent.withValues(alpha: .2 * t);
    final reflected = state.reflectionColor;
    final card = Material(
      color: Color.alphaBlend(tint, surface),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(lerpDouble(29, 26, t)!),
        side: selected ? BorderSide(color: ink, width: 2.5) : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: openWhenCollapsed || t > .9 ? onOpen : state.onFocus,
        onLongPress: onLongPress,
        child: Stack(
          children: [
            if (reflected != null && state.reflection > 0 && t < .5)
              Positioned.fill(
                child: FocusCardReflection(
                  color: reflected,
                  strength: state.reflection * (1 - 2 * t),
                  fromBelow: state.reflectionFromBelow,
                ),
              ),
            CustomMultiChildLayout(
              delegate: FocusCardLayoutDelegate(focus: t),
              children: [
                LayoutId(
                  id: FocusCardSlot.media,
                  // Pills skip the media entirely: no image decode until a
                  // card is close to focus.
                  child: t < _mediaStart
                      ? const SizedBox.shrink()
                      : Opacity(
                          opacity: _fade.transform(t),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: ColoredBox(
                                color: LinkVaultThemeTokens.surface(context),
                                child: SizedBox.expand(child: media),
                              ),
                            ),
                          ),
                        ),
                ),
                LayoutId(
                  id: FocusCardSlot.footer,
                  child: _footer(context, t, shrink),
                ),
              ],
            ),
            if (actions != null && t >= _actionsStart)
              Positioned(
                top: 16,
                right: 16,
                child: Opacity(
                  opacity: _actionsFade.transform(t),
                  child: actions,
                ),
              ),
            if (leading != null) Positioned(top: 10, left: 12, child: leading!),
          ],
        ),
      ),
    );
    if (shrink <= 0) return card;
    // Edge pills: narrower and fainter, like items receding from focus.
    return LayoutBuilder(
      builder: (context, constraints) => Padding(
        padding: EdgeInsets.symmetric(
          horizontal: constraints.maxWidth * .05 * shrink,
        ),
        child: Opacity(opacity: 1 - .5 * shrink, child: card),
      ),
    );
  }

  Widget _footer(BuildContext context, double t, double shrink) {
    final style = Theme.of(context).textTheme.titleMedium?.copyWith(
      color: LinkVaultThemeTokens.ink(context),
      fontWeight: FontWeight.w800,
      fontSize: lerpDouble(15, 19, t)! * (1 - .22 * shrink),
      height: 1.2,
    );
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      primary: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, lerpDouble(10, 12, t)!, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: t > .5 ? 2 : 1,
              overflow: TextOverflow.ellipsis,
              style: style,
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
    );
  }
}
