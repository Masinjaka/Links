import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linkvault/app/linkvault_theme.dart';

import '../../../support/linkvault_test_harness.dart';

void main() {
  testWidgets('settings lead with the library, then appearance and links', (
    tester,
  ) async {
    await tester.pumpLinkVault('/settings');

    expect(find.text('SETTINGS'), findsOneWidget);
    expect(find.text('YOUR LIBRARY'), findsOneWidget);
    final counts = tester.widget<Text>(
      find.byKey(const Key('settings-library-counts')),
    );
    expect(counts.textSpan!.toPlainText(), '12 links  in 3 collections');
    expect(
      find.descendant(
        of: find.byKey(const Key('settings-tags-row')),
        matching: find.text('4'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('settings-archived-row')),
        matching: find.text('2'),
      ),
      findsOneWidget,
    );
    expect(find.text('Not backed up'), findsOneWidget);
    expect(find.text('Only on this phone'), findsOneWidget);
    expect(find.text('THEME'), findsOneWidget);
    expect(find.text('System'), findsOneWidget);
    expect(find.text('Light'), findsOneWidget);
    expect(find.text('Dark'), findsOneWidget);
    expect(find.text('ACCENT COLOR'), findsOneWidget);
    expect(find.text('LANGUAGE'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('French'), findsOneWidget);
    expect(find.text('Malagasy'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const Key('settings-erase-data-row')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('MOVE LINKS'), findsOneWidget);
    expect(find.text('Import links from CSV'), findsOneWidget);
    expect(find.text('Export links to CSV'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('erase data stays destructive at the bottom', (tester) async {
    await tester.pumpLinkVault('/settings');
    await tester.scrollUntilVisible(
      find.byKey(const Key('settings-erase-data-row')),
      200,
      scrollable: find.byType(Scrollable).first,
    );

    final eraseText = tester.widget<Text>(find.text('Erase data'));
    final eraseIcon = tester.widget<Icon>(
      find.descendant(
        of: find.byKey(const Key('settings-erase-data-row')),
        matching: find.byType(Icon),
      ),
    );
    expect(eraseText.style?.color, LinkVaultColors.destructive);
    expect(eraseText.style?.fontWeight, FontWeight.w900);
    expect(eraseIcon.color, LinkVaultColors.destructive);
  });

  testWidgets('settings fit a small phone without overflow', (tester) async {
    tester.view.physicalSize = const Size(375, 667);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpLinkVault('/settings');

    await tester.scrollUntilVisible(
      find.byKey(const Key('settings-erase-data-row')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.takeException(), isNull);
  });
}
