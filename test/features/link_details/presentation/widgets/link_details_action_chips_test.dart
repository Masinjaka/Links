import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/features/link_details/presentation/widget/link_details_action_chips.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_menu_action.dart';
import 'package:linkvault/shared/presentation/widgets/frosted_pill.dart';

import 'link_details_header_harness.dart';

const _order = [
  Key('link-details-open'),
  ValueKey('link-details-action-pin'),
  ValueKey('link-details-action-share'),
  ValueKey('link-details-action-archive'),
  Key('link-options-button'),
];

void main() {
  testWidgets('Open link leads the row, filled, then the other actions', (
    tester,
  ) async {
    await pumpHeaderPart(tester, (info) => LinkDetailsActionChips(info: info));

    final lefts = [
      for (final key in _order) tester.getTopLeft(find.byKey(key)).dx,
    ];
    expect(lefts.first, 24);
    for (var i = 1; i < lefts.length; i++) {
      expect(lefts[i], greaterThan(lefts[i - 1]));
    }
    for (final key in _order) {
      expect(tester.getSize(find.byKey(key)).height, 36);
    }
    final open = tester.widget<FrostedPill>(
      find.descendant(
        of: find.byKey(const Key('link-details-open')),
        matching: find.byType(FrostedPill),
      ),
    );
    expect(open.color, isNotNull);
    expect(find.text('Open link'), findsOneWidget);
  });

  testWidgets('each chip asks for its own action', (tester) async {
    final calls = await pumpHeaderPart(
      tester,
      (info) => LinkDetailsActionChips(info: info),
    );

    for (final key in _order) {
      await tester.ensureVisible(find.byKey(key));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(key));
    }

    expect(calls.opens, 1);
    expect(calls.options, 1);
    expect(calls.actions, [
      LinkMenuAction.pin,
      LinkMenuAction.share,
      LinkMenuAction.archive,
    ]);
  });

  testWidgets('a pinned link offers Unpin', (tester) async {
    await pumpHeaderPart(
      tester,
      (info) => LinkDetailsActionChips(info: info),
      link: headerLink(pinned: true),
    );

    expect(find.text('Unpin'), findsOneWidget);
    expect(find.byIcon(Icons.push_pin_rounded), findsOneWidget);
  });
}
