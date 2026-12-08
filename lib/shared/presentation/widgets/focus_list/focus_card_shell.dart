import 'package:flutter/material.dart';

import 'package:linkvault/shared/presentation/widgets/focus_list/focus_card_actions_overlay.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_card_body.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_card_frame.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_card_leading_overlay.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_item_scope.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_item_state.dart';

/// Visual card of a focus list. At focus 0 it is a pill with a centred
/// title; at 1 it shows [media] on top, then the title and [details].
/// Inside a focus carousel it follows the live [FocusItemScope] state:
/// the shell itself (ink, media, details, overlays) is built once, and on
/// each scroll frame only its small animated parts rebuild
/// ([FocusCardFrame], [FocusCardBody] and the overlays).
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

  /// Where the card is and how it is lit, when not in a [FocusItemScope].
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

  /// Splashes follow the card's rounded shape.
  static const _splashShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(28)),
  );

  @override
  Widget build(BuildContext context) {
    final leading = this.leading;
    final actions = this.actions;
    return FocusCardFrame(
      state: state,
      selected: selected,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          customBorder: _splashShape,
          onTap: _tapHandler(context),
          onLongPress: onLongPress,
          child: Stack(
            children: [
              FocusCardBody(
                state: state,
                title: title,
                hasLeading: leading != null,
                media: media,
                details: details,
              ),
              if (actions != null)
                Positioned(
                  top: 16,
                  right: 16,
                  child: FocusCardActionsOverlay(state: state, child: actions),
                ),
              // Top left on the open card, centred on a pill.
              if (leading != null)
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    child: FocusCardLeadingOverlay(
                      state: state,
                      child: leading,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// An open card opens; a pill comes into focus first. In a carousel the
  /// card isn't rebuilt as it opens, so this is decided on tap.
  VoidCallback? _tapHandler(BuildContext context) {
    if (FocusItemScope.read(context) == null) {
      return openWhenCollapsed || state.focus > .9 ? onOpen : state.onFocus;
    }
    return () {
      final live = FocusItemScope.read(context) ?? state;
      if (openWhenCollapsed || live.focus > .9) {
        onOpen?.call();
      } else {
        live.onFocus();
      }
    };
  }
}
