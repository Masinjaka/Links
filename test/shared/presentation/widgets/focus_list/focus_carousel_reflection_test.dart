import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/shared/presentation/widgets/focus_list/focus_carousel.dart';

import 'focus_item_probe.dart';

void main() {
  testWidgets('only the item under the focused one takes on its colour', (
    tester,
  ) async {
    final reflection = <int, double>{};
    final focus = <int, double>{};
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FocusCarousel(
            itemCount: 12,
            itemBuilder: (context, index, _) => FocusItemProbe(
              index: index,
              onState: (index, state) {
                reflection[index] = state.reflection;
                focus[index] = state.focus;
              },
            ),
          ),
        ),
      ),
    );
    await tester.drag(find.byType(CarouselView), const Offset(0, -300));
    await tester.pumpAndSettle();
    // Record only the items on screen once the list has settled.
    reflection.clear();
    focus.clear();
    await tester.drag(find.byType(CarouselView), const Offset(0, -1));
    await tester.pumpAndSettle();

    final focused = focus.entries.firstWhere((entry) => entry.value > .99).key;
    final reflecting = reflection.entries
        .where((entry) => entry.value > 0)
        .map((entry) => entry.key);
    expect(reflecting, [focused + 1]);
    expect(reflection[focused + 1], 1);
  });
}
