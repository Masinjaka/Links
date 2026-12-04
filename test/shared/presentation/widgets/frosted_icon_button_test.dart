import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/shared/presentation/widgets/frosted_icon_button.dart';

Future<void> _pump(WidgetTester tester, FrostedIconButton button) {
  return tester.pumpWidget(
    MaterialApp(
      theme: LinkVaultTheme.light(const Color(0xFFFF6262)),
      home: Scaffold(body: Center(child: button)),
    ),
  );
}

void main() {
  testWidgets('a round frosted button with a tooltip that taps', (
    tester,
  ) async {
    var taps = 0;
    await _pump(
      tester,
      FrostedIconButton(
        icon: Icons.push_pin_outlined,
        tooltip: 'Pin',
        size: 36,
        onPressed: () => taps++,
      ),
    );

    expect(find.byTooltip('Pin'), findsOneWidget);
    expect(tester.getSize(find.byType(FrostedIconButton)), const Size(36, 36));
    await tester.tap(find.byType(FrostedIconButton));
    expect(taps, 1);
  });

  testWidgets('when active it shows the active icon in the accent', (
    tester,
  ) async {
    await _pump(
      tester,
      FrostedIconButton(
        icon: Icons.favorite_border_rounded,
        activeIcon: Icons.favorite_rounded,
        active: true,
        tooltip: 'Remove favorite',
        onPressed: () {},
      ),
    );

    final icon = tester.widget<Icon>(find.byIcon(Icons.favorite_rounded));
    expect(icon.color, const Color(0xFFFF6262));
    expect(find.byIcon(Icons.favorite_border_rounded), findsNothing);
  });
}
