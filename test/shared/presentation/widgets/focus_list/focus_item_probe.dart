import 'package:flutter/widgets.dart';

import 'package:linkvault/shared/presentation/widgets/focus_list/focus_item_scope.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_item_state.dart';

/// Test item of a focus carousel: shows 'item [index]' and reports the
/// live state it is drawn with, as a card shell would follow it.
class FocusItemProbe extends StatelessWidget {
  const FocusItemProbe({super.key, required this.index, required this.onState});

  final int index;
  final void Function(int index, FocusItemState state) onState;

  @override
  Widget build(BuildContext context) {
    onState(index, FocusItemScope.maybeOf(context)!);
    return Text('item $index');
  }
}
