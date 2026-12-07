import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linkvault/app/linkvault_theme.dart';

import '../../../support/linkvault_test_harness.dart';

Finder _inRow(String row, String text) =>
    find.descendant(of: find.byKey(Key(row)), matching: find.text(text));

Future<void> _scrollToErase(WidgetTester tester) {
  return tester.scrollUntilVisible(
    find.byKey(const Key('settings-erase-data-row')),
    200,
    scrollable: find.byType(Scrollable).first,
  );
}

void main() {
  testWidgets('settings lead with the backup, then the library and looks', (
    tester,
  ) async {
    await tester.pumpLinkVault('/settings');

    expect(find.text('SETTINGS'), findsOneWidget);
    expect(find.text('Not backed up'), findsOneWidget);
    expect(find.text('Only on this phone'), findsOneWidget);
    expect(find.text('LIBRARY · 12 LINKS'), findsOneWidget);
    expect(_inRow('settings-tags-row', '4'), findsOneWidget);
    expect(_inRow('settings-archived-row', '2'), findsOneWidget);
    expect(find.text('Import from CSV'), findsOneWidget);
    expect(find.text('Export to CSV'), findsOneWidget);

    await _scrollToErase(tester);
    expect(find.text('APPEARANCE'), findsOneWidget);
    expect(_inRow('settings-theme-row', 'Light'), findsOneWidget);
    expect(_inRow('settings-language-row', 'English'), findsOneWidget);
    expect(find.byKey(const Key('settings-accent-red')), findsOneWidget);
    expect(find.byKey(const Key('settings-sign-out')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('erase all data is the one red row', (tester) async {
    await tester.pumpLinkVault('/settings');
    await _scrollToErase(tester);

    final eraseText = tester.widget<Text>(find.text('Erase all data'));
    final eraseIcon = tester.widget<Icon>(
      find.descendant(
        of: find.byKey(const Key('settings-erase-data-row')),
        matching: find.byType(Icon),
      ),
    );
    expect(eraseText.style?.color, LinkVaultColors.destructive);
    expect(eraseText.style?.fontWeight, FontWeight.w700);
    expect(eraseIcon.color, LinkVaultColors.destructive);
  });

  testWidgets('settings fit a small phone without overflow', (tester) async {
    tester.view.physicalSize = const Size(375, 667);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpLinkVault('/settings');

    await _scrollToErase(tester);
    expect(tester.takeException(), isNull);
  });
}
