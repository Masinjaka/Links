import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/shared/presentation/widgets/spotlight_surface.dart';

LinearGradient _gradient(WidgetTester tester) {
  final box = tester.widget<DecoratedBox>(
    find.descendant(
      of: find.byType(SpotlightSurface),
      matching: find.byType(DecoratedBox),
    ),
  );
  return (box.decoration as BoxDecoration).gradient! as LinearGradient;
}

Widget _host(Color? wash) => MaterialApp(
  theme: ThemeData.dark(),
  home: SpotlightSurface(wash: wash, child: const SizedBox.expand()),
);

void main() {
  testWidgets('the picture colour washes down from the top', (tester) async {
    await tester.pumpWidget(_host(Colors.purple));

    final colors = _gradient(tester).colors;
    expect(colors.first, Colors.purple.withValues(alpha: .5));
    expect(colors.last.a, 0);
  });

  testWidgets('a new colour eases in instead of jumping', (tester) async {
    await tester.pumpWidget(_host(Colors.purple));
    await tester.pumpWidget(_host(Colors.teal));
    await tester.pump(SpotlightSurface.duration ~/ 3);

    final midway = _gradient(tester).colors.first;
    expect(midway, isNot(Colors.purple.withValues(alpha: .5)));
    expect(midway, isNot(Colors.teal.withValues(alpha: .5)));

    await tester.pumpAndSettle();
    expect(_gradient(tester).colors.first, Colors.teal.withValues(alpha: .5));
  });

  testWidgets('without a picture it glows with the accent', (tester) async {
    await tester.pumpWidget(_host(null));

    expect(_gradient(tester).colors.first.a, closeTo(.24, .01));
  });
}
