import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/shared/presentation/widgets/focus_list/focus_card_title_scale.dart';

void main() {
  Future<BoxConstraints?> pumpScaled(
    WidgetTester tester, {
    VoidCallback? onTap,
  }) async {
    BoxConstraints? seen;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 100),
            child: FocusCardTitleScale(
              scale: .5,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  seen = constraints;
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onTap,
                    child: const SizedBox(
                      key: Key('scaled-child'),
                      width: 120,
                      height: 40,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
    return seen;
  }

  testWidgets('lays the child out in the room divided by the scale', (
    tester,
  ) async {
    final seen = await pumpScaled(tester);

    expect(seen!.maxWidth, 200);
    expect(
      tester.getSize(find.byType(FocusCardTitleScale)),
      const Size(60, 20),
    );
  });

  testWidgets('draws and hit-tests the child at its scaled size', (
    tester,
  ) async {
    var taps = 0;
    await pumpScaled(tester, onTap: () => taps++);

    final rect = tester.getRect(find.byKey(const Key('scaled-child')));
    expect(rect, const Rect.fromLTWH(0, 0, 60, 20));

    await tester.tapAt(const Offset(55, 15));
    await tester.tapAt(const Offset(80, 15));
    expect(taps, 1);
  });
}
