import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/app/widgets/primary_add_button.dart';

import '../../../../support/linkvault_test_harness.dart';

void main() {
  testWidgets('picking a link fills the new collection\'s cover', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpLinkVault('/collections');

    await tester.tap(find.byType(PrimaryAddButton));
    await tester.pumpAndSettle();
    expect(find.text('ADD LINKS'), findsOneWidget);
    expect(find.text('0 links'), findsOneWidget);

    await tester.tap(
      find.byKey(ValueKey('collection-shortlist-link-${primaryLink.link.id}')),
    );
    await tester.pumpAndSettle();

    expect(find.text('1 link'), findsOneWidget);
    expect(find.text('ADD LINKS · 1 PICKED'), findsOneWidget);
  });

  testWidgets('a quick icon becomes the cover icon', (tester) async {
    tester.view.physicalSize = const Size(390, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpLinkVault('/collections');

    await tester.tap(find.byType(PrimaryAddButton));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('collection-icon-choice-palette')),
    );
    await tester.pumpAndSettle();

    final cover = find.byKey(const Key('collection-cover-editor'));
    expect(
      find.descendant(of: cover, matching: find.byIcon(Icons.palette_rounded)),
      findsOneWidget,
    );
  });
}
