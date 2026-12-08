import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/shared/presentation/widgets/focus_list/focus_card_shell.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_carousel.dart';

void main() {
  late Map<int, int> builds;

  Widget host(FocusCarouselItemBuilder builder) => MaterialApp(
    home: Scaffold(
      body: SizedBox(
        width: 360,
        height: 700,
        child: FocusCarousel(itemCount: 20, itemBuilder: builder),
      ),
    ),
  );

  Widget shellOf(BuildContext context, int index, state) {
    builds[index] = (builds[index] ?? 0) + 1;
    return FocusCardShell(state: state, title: 'item $index', onOpen: () {});
  }

  setUp(() => builds = {});

  testWidgets('scrolling does not build the items again', (tester) async {
    await tester.pumpWidget(host(shellOf));
    final first = Map.of(builds);

    await tester.fling(find.byType(CarouselView), const Offset(0, -60), 1500);
    await tester.pumpAndSettle();

    for (final entry in first.entries) {
      expect(builds[entry.key], entry.value, reason: 'item ${entry.key}');
    }
  });

  testWidgets('the shell still follows the scroll', (tester) async {
    await tester.pumpWidget(host(shellOf));
    double radiusOf(int index) {
      final surface = tester.widget<DecoratedBox>(
        find.descendant(
          of: find.widgetWithText(FocusCardShell, 'item $index'),
          matching: find.byKey(const Key('focus-card-surface')),
        ),
      );
      final decoration = surface.decoration as BoxDecoration;
      return (decoration.borderRadius! as BorderRadius).topLeft.x;
    }

    final before = radiusOf(0);
    await tester.fling(find.byType(CarouselView), const Offset(0, -60), 1500);
    await tester.pumpAndSettle();

    expect(before, lessThan(radiusOf(0)));
  });

  testWidgets('a new item builder builds the items again', (tester) async {
    await tester.pumpWidget(host(shellOf));
    final first = builds[0]!;

    await tester.pumpWidget(host((c, i, s) => shellOf(c, i, s)));

    expect(builds[0], first + 1);
  });

  testWidgets('scrolling does not rebuild a card\'s picture', (tester) async {
    final media = <int, int>{};
    await tester.pumpWidget(
      host(
        (context, index, state) => FocusCardShell(
          state: state,
          title: 'item $index',
          onOpen: () {},
          media: _CountingMedia(
            onBuild: () => media[index] = (media[index] ?? 0) + 1,
          ),
        ),
      ),
    );
    expect(media[0], 1);

    await tester.fling(find.byType(CarouselView), const Offset(0, -60), 1500);
    await tester.pumpAndSettle();

    // Item 0 folded into the pill beside the focus, its picture kept.
    expect(media[0], 1);
  });
}

class _CountingMedia extends StatelessWidget {
  const _CountingMedia({required this.onBuild});

  final VoidCallback onBuild;

  @override
  Widget build(BuildContext context) {
    onBuild();
    return const ColoredBox(color: Colors.teal);
  }
}
