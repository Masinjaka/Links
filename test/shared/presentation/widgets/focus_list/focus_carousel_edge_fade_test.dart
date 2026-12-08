import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/shared/presentation/widgets/focus_list/focus_carousel.dart';

void main() {
  Future<LinearGradient> pumpFade(WidgetTester tester, Color page) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(scaffoldBackgroundColor: page),
        home: Scaffold(
          body: SizedBox(
            width: 360,
            height: 700,
            child: FocusCarousel(
              itemCount: 12,
              itemBuilder: (context, index, state) => Text('item $index'),
            ),
          ),
        ),
      ),
    );
    final fade = tester.widget<DecoratedBox>(
      find.byKey(const Key('focus-carousel-edge-fade')),
    );
    return (fade.decoration as BoxDecoration).gradient! as LinearGradient;
  }

  testWidgets('the list fades out without drawing it offscreen', (
    tester,
  ) async {
    await pumpFade(tester, Colors.white);

    expect(find.byType(ShaderMask), findsNothing);
  });

  testWidgets('the edges take the page colour; the middle stays clear', (
    tester,
  ) async {
    const page = Color(0xFF121212);
    final gradient = await pumpFade(tester, page);

    expect(gradient.colors.first, page);
    expect(gradient.colors.last, page);
    expect(gradient.colors[1].a, 0);
    expect(gradient.colors[2].a, 0);
  });
}
