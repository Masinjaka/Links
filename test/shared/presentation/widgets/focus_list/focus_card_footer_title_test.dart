import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/shared/presentation/widgets/focus_list/focus_card_footer.dart';

void main() {
  const title = 'Forms in Motion';

  Future<void> pumpFooter(
    WidgetTester tester, {
    required double focus,
    required double shrink,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 360,
            height: 200,
            child: FocusCardFooter(
              title: title,
              focus: focus,
              shrink: shrink,
              fade: 1,
              hasLeading: false,
            ),
          ),
        ),
      ),
    );
  }

  RenderParagraph paragraph(WidgetTester tester) =>
      tester.renderObject<RenderParagraph>(find.text(title));

  testWidgets('the title keeps one layout as the card folds and recedes', (
    tester,
  ) async {
    await pumpFooter(tester, focus: 1, shrink: 0);
    final open = paragraph(tester).size;

    for (final (focus, shrink) in [(.5, 0.0), (0.0, 0.0), (0.0, .6)]) {
      await pumpFooter(tester, focus: focus, shrink: shrink);
      expect(paragraph(tester).text.style?.fontSize, FocusCardFooter.titleSize);
      expect(paragraph(tester).size, open);
    }
  });

  testWidgets('the shown title size follows the scroll without steps', (
    tester,
  ) async {
    Future<double> shownHeight(double shrink) async {
      await pumpFooter(tester, focus: 0, shrink: shrink);
      return tester.getRect(find.text(title)).height;
    }

    final at = await shownHeight(.30);
    final next = await shownHeight(.301);

    expect(next, lessThan(at));
    expect(
      at,
      moreOrLessEquals(
        paragraph(tester).size.height *
            FocusCardFooter.sizeOf(0, .30) /
            FocusCardFooter.titleSize,
      ),
    );
  });
}
