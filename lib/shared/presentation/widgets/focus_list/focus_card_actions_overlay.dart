import 'package:flutter/widgets.dart';

import 'package:linkvault/shared/presentation/widgets/focus_list/focus_item_scope.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_item_state.dart';

/// Controls over an open focus card's media (pin, favourite): absent on
/// pills, fading in over the last part of the opening.
class FocusCardActionsOverlay extends StatelessWidget {
  const FocusCardActionsOverlay({
    super.key,
    required this.state,
    required this.child,
  });

  /// Used outside a focus carousel; inside, the live state is followed.
  final FocusItemState state;
  final Widget child;

  static const start = .6;
  static const _fade = Interval(start, 1);

  @override
  Widget build(BuildContext context) {
    final t = FocusItemScope.of(context, state).focus.clamp(0.0, 1.0);
    if (t < start) return const SizedBox.shrink();
    return Opacity(opacity: _fade.transform(t), child: child);
  }
}
