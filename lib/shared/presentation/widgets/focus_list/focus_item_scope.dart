import 'package:flutter/widgets.dart';

import 'package:linkvault/shared/presentation/widgets/focus_list/focus_item_state.dart';

/// Live [FocusItemState] of one carousel item. The carousel updates it on
/// every scroll frame, so only the widgets that read it (the small animated
/// parts of a card) rebuild, while the card's content (pictures, details,
/// ink) is built once.
class FocusItemScope extends InheritedWidget {
  const FocusItemScope({super.key, required this.state, required super.child});

  final FocusItemState state;

  /// The nearest live state, or null outside a focus carousel.
  static FocusItemState? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FocusItemScope>()?.state;

  /// The live state, or [fallback] outside a focus carousel; rebuilds the
  /// caller as it changes.
  static FocusItemState of(BuildContext context, FocusItemState fallback) =>
      maybeOf(context) ?? fallback;

  /// The live state right now, without following it (for callbacks).
  static FocusItemState? read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<FocusItemScope>()?.state;

  @override
  bool updateShouldNotify(FocusItemScope oldWidget) => oldWidget.state != state;
}
