import 'package:flutter/widgets.dart';

import 'package:linkvault/shared/presentation/widgets/focus_list/focus_card_frame.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_item_scope.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_item_state.dart';

/// Overlay of a focus card shown in every state (e.g. a selection check):
/// centred on the left of a pill, top left on the open card.
class FocusCardLeadingOverlay extends StatelessWidget {
  const FocusCardLeadingOverlay({
    super.key,
    required this.state,
    required this.child,
  });

  /// Used outside a focus carousel; inside, the live state is followed.
  final FocusItemState state;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final state = FocusItemScope.of(context, this.state);
    return Align(
      alignment: Alignment.lerp(
        Alignment.centerLeft,
        Alignment.topLeft,
        state.focus.clamp(0.0, 1.0),
      )!,
      child: Opacity(opacity: FocusCardFrame.fadeOf(state), child: child),
    );
  }
}
