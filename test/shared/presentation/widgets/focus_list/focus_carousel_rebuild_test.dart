import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/shared/presentation/widgets/focus_list/focus_carousel.dart';

import 'focus_item_probe.dart';

void main() {
  Widget host(double height, {int seed = 0}) {
    return MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            key: ValueKey(seed),
            width: 360,
            height: height,
            child: FocusCarousel(
              itemCount: 12,
              itemBuilder: (context, index, state) =>
                  ColoredBox(color: Colors.teal, child: Text('item $index')),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('rebuilding the parent after scrolling throws nothing', (
    tester,
  ) async {
    await tester.pumpWidget(host(700));
    await tester.drag(find.byType(CarouselView), const Offset(0, -300));
    await tester.pumpAndSettle();

    await tester.pumpWidget(host(700));
    await tester.pump();

    expect(tester.takeException(), isNull);
  });

  testWidgets('a height change after scrolling throws nothing', (tester) async {
    await tester.pumpWidget(host(700));
    await tester.drag(find.byType(CarouselView), const Offset(0, -300));
    await tester.pumpAndSettle();

    await tester.pumpWidget(host(520));
    await tester.pump();
    await tester.pumpWidget(host(760));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.textContaining('item'), findsWidgets);
  });

  testWidgets('one item is fully focused after its slots resize or collapse', (
    tester,
  ) async {
    final focus = <int, double>{};
    Widget tracked(double height) => MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: 360,
            height: height,
            child: FocusCarousel(
              itemCount: 12,
              itemBuilder: (context, index, _) => FocusItemProbe(
                index: index,
                onState: (index, state) => focus[index] = state.focus,
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpWidget(tracked(700));
    await tester.drag(find.byType(CarouselView), const Offset(0, -300));
    await tester.pumpAndSettle();
    for (final height in [430.0, 0.0, 700.0]) {
      await tester.pumpWidget(tracked(height));
      await tester.pumpAndSettle();
    }
    focus.clear();
    await tester.drag(find.byType(CarouselView), const Offset(0, -1));
    await tester.pumpAndSettle();

    final focused = focus.values.where((value) => value > .99);
    final between = focus.values.where((value) => value > .01 && value < .99);
    expect(focused, hasLength(1));
    expect(between, isEmpty);
  });
}
