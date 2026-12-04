import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/app/linkvault_theme_tokens.dart';
import 'package:linkvault/shared/presentation/widgets/compact_pill_button.dart';

void main() {
  Future<Material> pumpPill(
    WidgetTester tester,
    VoidCallback? onPressed,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: CompactPillButton(label: 'Add link', onPressed: onPressed),
          ),
        ),
      ),
    );
    return tester.widget<Material>(
      find.descendant(
        of: find.byType(CompactPillButton),
        matching: find.byType(Material),
      ),
    );
  }

  testWidgets('an enabled pill is filled with the accent', (tester) async {
    final material = await pumpPill(tester, () {});
    final context = tester.element(find.byType(CompactPillButton));

    expect(material.color, LinkVaultThemeTokens.primary(context));
  });

  testWidgets('a disabled pill turns neutral instead of a faded accent', (
    tester,
  ) async {
    final material = await pumpPill(tester, null);
    final context = tester.element(find.byType(CompactPillButton));

    expect(
      material.color,
      LinkVaultThemeTokens.ink(context).withValues(alpha: .1),
    );
    expect(find.byType(Opacity), findsNothing);
    final label = tester.widget<Text>(find.text('Add link'));
    expect(
      label.style?.color,
      LinkVaultThemeTokens.secondaryInk(context, alpha: .5),
    );
  });
}
