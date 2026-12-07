import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/features/link_details/presentation/widget/link_details_action_list.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_menu_action.dart';

import 'link_details_header_harness.dart';

const _order = [
  Key('link-details-open'),
  ValueKey('link-details-action-favourite'),
  ValueKey('link-details-action-pin'),
  ValueKey('link-details-action-share'),
  ValueKey('link-details-action-archive'),
  Key('link-options-button'),
];

void main() {
  testWidgets('six labelled rows, Open link first', (tester) async {
    await pumpHeaderPart(tester, (info) => LinkDetailsActionList(info: info));

    final tops = [
      for (final key in _order) tester.getTopLeft(find.byKey(key)).dy,
    ];
    for (var i = 1; i < tops.length; i++) {
      expect(tops[i] - tops[i - 1], 38);
    }
    for (final label in [
      'Open link',
      'Favorite',
      'Pin',
      'Share',
      'Archive',
      'Options',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
  });

  testWidgets('each row asks for its own action', (tester) async {
    final calls = await pumpHeaderPart(
      tester,
      (info) => LinkDetailsActionList(info: info),
    );

    for (final key in _order) {
      await tester.tap(find.byKey(key));
    }

    expect(calls.opens, 1);
    expect(calls.options, 1);
    expect(calls.actions, [
      LinkMenuAction.favourite,
      LinkMenuAction.pin,
      LinkMenuAction.share,
      LinkMenuAction.archive,
    ]);
  });

  testWidgets('a favourite shows a filled heart', (tester) async {
    await pumpHeaderPart(
      tester,
      (info) => LinkDetailsActionList(info: info),
      link: headerLink(favourite: true),
    );

    expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
    expect(find.byIcon(Icons.favorite_border_rounded), findsNothing);
  });
}
