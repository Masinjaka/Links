import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/shared/presentation/widgets/focus_list/focus_card_shell.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_item_state.dart';

void main() {
  const picture = Key('picture');

  Future<void> pumpCard(
    WidgetTester tester, {
    required double focus,
    bool near = false,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 360,
            height: 64 + 356 * focus,
            child: FocusCardShell(
              state: FocusItemState(
                focus: focus,
                shrink: 0,
                onFocus: () {},
                near: near,
              ),
              title: 'Forms in Motion',
              onOpen: () {},
              media: const ColoredBox(key: picture, color: Colors.teal),
            ),
          ),
        ),
      ),
    );
  }

  double pictureOpacity(WidgetTester tester) {
    final fade = find.ancestor(
      of: find.byKey(picture),
      matching: find.byType(Opacity),
    );
    return tester.widget<Opacity>(fade.first).opacity;
  }

  testWidgets('a pill far from the focus builds no picture', (tester) async {
    await pumpCard(tester, focus: 0);

    expect(find.byKey(picture), findsNothing);
  });

  testWidgets('the pill beside the focus loads its picture unseen', (
    tester,
  ) async {
    await pumpCard(tester, focus: 0, near: true);

    expect(find.byKey(picture), findsOneWidget);
    expect(pictureOpacity(tester), 0);
  });

  testWidgets('the picture is fully in view while a card is half open', (
    tester,
  ) async {
    await pumpCard(tester, focus: .5);

    expect(pictureOpacity(tester), 1);
  });
}
