import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/shared/presentation/widgets/focus_list/focus_card_shell.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_item_state.dart';

void main() {
  Future<Color> cardColor(WidgetTester tester, {required double focus}) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 360,
            height: focus > 0 ? 420 : 64,
            child: FocusCardShell(
              state: FocusItemState(
                focus: focus,
                shrink: 0,
                onFocus: () {},
                accent: Colors.teal,
              ),
              title: 'Forms in Motion',
              onOpen: () {},
            ),
          ),
        ),
      ),
    );
    final material = tester.widget<Material>(
      find
          .descendant(
            of: find.byType(FocusCardShell),
            matching: find.byType(Material),
          )
          .first,
    );
    return material.color!;
  }

  testWidgets('a pill lets the backdrop show through', (tester) async {
    final color = await cardColor(tester, focus: 0);

    expect(color.a, greaterThan(0));
    expect(color.a, lessThan(.2));
  });

  testWidgets('the focused card stays see-through as it takes its colour', (
    tester,
  ) async {
    final pill = await cardColor(tester, focus: 0);
    final focused = await cardColor(tester, focus: 1);

    expect(focused.a, lessThan(1));
    expect(focused, isNot(pill));
  });
}
