import 'package:flutter/widgets.dart';

import 'package:linkvault/shared/presentation/widgets/focus_list/focus_item_scope.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_item_state.dart';

/// Builds one item from where it currently is in the carousel. The state
/// it is given is a snapshot: the item follows the live one through
/// [FocusItemScope] (as [FocusCardShell] does).
typedef FocusCarouselItemBuilder =
    Widget Function(BuildContext context, int index, FocusItemState state);

/// One carousel item. Its content is built once and kept while the list
/// scrolls; only the [FocusItemScope] around it changes from frame to frame.
/// It is built again when the carousel gets a new [builder] (new data,
/// selection), for another [index], or when what the builder read from the
/// context changes.
class FocusCarouselItem extends StatefulWidget {
  const FocusCarouselItem({
    super.key,
    required this.index,
    required this.state,
    required this.builder,
  });

  final int index;
  final FocusItemState state;
  final FocusCarouselItemBuilder builder;

  @override
  State<FocusCarouselItem> createState() => _FocusCarouselItemState();
}

class _FocusCarouselItemState extends State<FocusCarouselItem> {
  Widget? _content;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _content = null;
  }

  @override
  void didUpdateWidget(FocusCarouselItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.builder != widget.builder ||
        oldWidget.index != widget.index) {
      _content = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FocusItemScope(
      state: widget.state,
      child: _content ??= widget.builder(context, widget.index, widget.state),
    );
  }
}
