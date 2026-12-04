import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linkvault/features/settings/presentation/widgets/settings_theme_tile.dart';

import '../../../support/linkvault_test_harness.dart';

bool _selected(WidgetTester tester, Key key) {
  return tester.widget<SettingsThemeTile>(find.byKey(key)).selected;
}

void main() {
  testWidgets('theme tiles switch the theme in place', (tester) async {
    await tester.pumpLinkVault('/settings');

    expect(_selected(tester, const Key('settings-theme-light')), isTrue);
    await tester.tap(find.byKey(const Key('settings-theme-dark')));
    await tester.pumpAndSettle();

    expect(_selected(tester, const Key('settings-theme-dark')), isTrue);
    expect(_selected(tester, const Key('settings-theme-light')), isFalse);
    expect(
      Theme.of(tester.element(find.text('SETTINGS'))).brightness,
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
    await tester.tap(find.byKey(const Key('settings-accent-green')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Material>(find.byKey(buttonKey)).color,
      const Color(0xFF30D158),
    );
  });

  testWidgets('the language track translates the app', (tester) async {
    await tester.pumpLinkVault('/settings');

    await tester.tap(find.byKey(const Key('settings-language-malagasy')));
    await tester.pumpAndSettle();
    expect(find.text('FITENY'), findsOneWidget);
    expect(find.text('Malagasy'), findsOneWidget);

    await tester.tap(find.byKey(const Key('settings-language-english')));
    await tester.pumpAndSettle();
    expect(find.text('LANGUAGE'), findsOneWidget);
  });
}
