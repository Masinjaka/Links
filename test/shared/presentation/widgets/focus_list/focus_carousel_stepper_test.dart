import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/shared/presentation/widgets/focus_list/focus_carousel.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_carousel_stepper.dart';

import 'focus_item_probe.dart';

void main() {
  late Map<int, double> focus;
  final carousel = find.byType(CarouselView);

  Future<void> pump(WidgetTester tester, {int itemCount = 30}) {
    focus = {};
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: 360,
              height: 700,
              child: FocusCarousel(
                itemCount: itemCount,
                itemBuilder: (context, index, _) => FocusItemProbe(
                  index: index,
                  onState: (index, state) => focus[index] = state.focus,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The built card closest to the focused slot.
  int nearest() {
    final built = focus.entries.where(
      (entry) => find.text('item ${entry.key}').evaluate().isNotEmpty,
    );
    return built.reduce((a, b) => a.value >= b.value ? a : b).key;
  }

  Future<void> swipe(WidgetTester tester, double dy, double speed) async {
    await tester.fling(carousel, Offset(0, dy), speed);
    await tester.pumpAndSettle();
  }

  testWidgets('a quick swipe up moves to the next card only', (tester) async {
    await pump(tester);
    await swipe(tester, -40, 1500);
    expect(nearest(), 1);
    await swipe(tester, -40, 8000);
    expect(nearest(), 2);
  });

  testWidgets('after a swipe, the change of card plays out as an animation', (
    tester,
  ) async {
    await pump(tester);
    await tester.fling(carousel, const Offset(0, -120), 3000);
    // Under the finger the cards only began to change places.
    expect(focus[1], lessThan(.5));
    await tester.pump(const Duration(milliseconds: 40));
    final early = focus[1]!;
    await tester.pump(const Duration(milliseconds: 40));
    final later = focus[1]!;
    expect(early, inExclusiveRange(0, 1));
    expect(later, greaterThan(early));
    // And it is over quickly.
    await tester.pump(FocusCarouselStepper.swipeGlide);
    expect(focus[1], moreOrLessEquals(1, epsilon: .01));
    expect(nearest(), 1);
  });

  testWidgets('even a long, fast swipe moves one card only', (tester) async {
    await pump(tester);
    // 400 px in 100 ms: the finger alone covers several cards' worth.
    await swipe(tester, -400, 4000);
    expect(nearest(), 1);
  });

  testWidgets('a quick swipe down moves to the previous card only', (
    tester,
  ) async {
    await pump(tester);
    for (var i = 0; i < 3; i++) {
      await swipe(tester, -40, 3000);
    }
    await swipe(tester, 40, 8000);
    expect(nearest(), 2);
  });

  /// Drags [steps] × 12 px up, one move every [every], then rests the
  /// finger before lifting it; returns the card in view before lifting.
  Future<int> dragAndRest(
    WidgetTester tester, {
    required int steps,
    required Duration every,
  }) async {
    final gesture = await tester.startGesture(tester.getCenter(carousel));
    var time = Duration.zero;
    for (var i = 0; i < steps; i++) {
      time += every;
      await gesture.moveBy(const Offset(0, -12), timeStamp: time);
      await tester.pump(every);
    }
    // The finger rests before lifting: no swipe speed left.
    for (var i = 0; i < 5; i++) {
      time += const Duration(milliseconds: 40);
      await gesture.moveBy(Offset.zero, timeStamp: time);
      await tester.pump(const Duration(milliseconds: 40));
    }
    final inView = nearest();
    await gesture.up(timeStamp: time);
    await tester.pumpAndSettle();
    return inView;
  }

  testWidgets('a slow drag follows the finger; the card in view stays', (
    tester,
  ) async {
    await pump(tester);
    final inView = await dragAndRest(
      tester,
      steps: 40,
      every: const Duration(milliseconds: 40),
    );
    expect(inView, greaterThan(2));
    expect(nearest(), inView);
  });

  testWidgets('a fast drag held past a swipe follows the finger too', (
    tester,
  ) async {
    await pump(tester);
    final inView = await dragAndRest(
      tester,
      steps: 50,
      every: const Duration(milliseconds: 10),
    );
    expect(inView, greaterThan(2));
    expect(nearest(), inView);
  });

  testWidgets('a tiny slow drag settles back on the same card', (tester) async {
    await pump(tester);
    await tester.drag(carousel, const Offset(0, -6));
    await tester.pumpAndSettle();
    expect(nearest(), 0);
  });

  testWidgets('stays within the first and last cards', (tester) async {
    await pump(tester, itemCount: 2);
    await swipe(tester, 40, 3000);
    expect(nearest(), 0);
    await swipe(tester, -40, 3000);
    await swipe(tester, -40, 3000);
    expect(nearest(), 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pulling down at the top reports overscroll', (tester) async {
    final overscrolls = <double>[];
    await pump(tester);
    await tester.pumpWidget(
      NotificationListener<OverscrollNotification>(
        onNotification: (notification) {
          if (notification.dragDetails != null) {
            overscrolls.add(notification.overscroll);
          }
          return false;
        },
        child: tester.widget(find.byType(MaterialApp)),
      ),
    );
    await tester.drag(carousel, const Offset(0, 200));
    await tester.pumpAndSettle();
    expect(overscrolls, isNotEmpty);
    expect(overscrolls.every((value) => value < 0), isTrue);
  });
}
