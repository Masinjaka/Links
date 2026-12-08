import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_card_footer.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_card_frame.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_card_layout_delegate.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_item_scope.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_item_state.dart';

/// Media on top and the title footer of a focus card, laid out for how
/// open the card is right now. [media] and [details] are passed through
/// unchanged, so following the scroll never rebuilds them.
class FocusCardBody extends StatelessWidget {
  const FocusCardBody({
    super.key,
    required this.state,
    required this.title,
    required this.hasLeading,
    this.media,
    this.details,
  });

  /// Used outside a focus carousel; inside, the live state is followed.
  final FocusItemState state;
  final String title;
  final bool hasLeading;
  final Widget? media;
  final Widget? details;

  static const mediaStart = .2;
  static const _fade = Interval(mediaStart, .45, curve: Curves.easeOut);

  @override
  Widget build(BuildContext context) {
    final state = FocusItemScope.of(context, this.state);
    final t = state.focus.clamp(0.0, 1.0);
    return CustomMultiChildLayout(
      delegate: FocusCardLayoutDelegate(focus: t),
      children: [
        LayoutId(
          id: FocusCardSlot.media,
          // Pills skip the media (loaded unseen beside the focus).
          child: t < mediaStart && !state.near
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
          child: FocusCardFooter(
            title: title,
            details: details,
            focus: t,
            shrink: state.shrink,
            fade: FocusCardFrame.fadeOf(state),
            hasLeading: hasLeading,
          ),
        ),
      ],
    );
  }
}
