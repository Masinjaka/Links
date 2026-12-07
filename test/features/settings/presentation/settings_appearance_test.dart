import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/linkvault_test_harness.dart';

Future<void> _tapRow(WidgetTester tester, String key) async {
  final row = find.byKey(Key(key));
  await tester.ensureVisible(row);
  await tester.pumpAndSettle();
  await tester.tap(row);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the theme sheet switches the theme in place', (tester) async {
    await tester.pumpLinkVault('/settings');

    await _tapRow(tester, 'settings-theme-row');
    expect(find.byKey(const Key('choice-bottom-sheet')), findsOneWidget);
    expect(find.text('Follows your phone'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('settings-theme-dark')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('choice-bottom-sheet')), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const Key('settings-theme-row')),
        matching: find.text('Dark'),
      ),
      findsOneWidget,
    );
    expect(
      Theme.of(
        tester.element(find.byKey(const Key('settings-theme-row'))),
      ).brightness,
      Brightness.dark,
    );
  });

  testWidgets('accent dots recolour the add action at once', (tester) async {
    await tester.pumpLinkVault('/settings');
    const buttonKey = Key('primary-add-button-material');

    expect(
      tester.widget<Material>(find.byKey(buttonKey)).color,
      const Color(0xFFFF6262),
    );
    final green = find.byKey(const Key('settings-accent-green'));
    await tester.ensureVisible(green);
    await tester.pumpAndSettle();
    await tester.tap(green);
    await tester.pumpAndSettle();
    expect(
      tester.widget<Material>(find.byKey(buttonKey)).color,
      const Color(0xFF30D158),
    );
  });

  testWidgets('the language sheet translates the app', (tester) async {
    await tester.pumpLinkVault('/settings');

    await _tapRow(tester, 'settings-language-row');
    await tester.tap(find.byKey(const ValueKey('settings-language-malagasy')));
    await tester.pumpAndSettle();
    expect(find.text('FISEHOANA'), findsOneWidget);
    expect(find.text('Fiteny'), findsOneWidget);

    await _tapRow(tester, 'settings-language-row');
    await tester.tap(find.byKey(const ValueKey('settings-language-english')));
    await tester.pumpAndSettle();
    expect(find.text('APPEARANCE'), findsOneWidget);
  });
}
