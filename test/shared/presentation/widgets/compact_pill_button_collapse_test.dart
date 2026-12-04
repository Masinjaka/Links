import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/shared/presentation/widgets/compact_pill_button.dart';

Future<void> _pump(WidgetTester tester, double room) {
  return tester.pumpWidget(
    MaterialApp(
      theme: LinkVaultTheme.light(const Color(0xFFFF6262)),
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: room,
            child: Row(
              children: [
                Flexible(
                  child: CompactPillButton(
                    label: 'Add links',
                    icon: Icons.add_rounded,
                    collapseToIcon: true,
                    onPressed: () {},
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('with room the pill keeps its whole label', (tester) async {
    await _pump(tester, 300);

    expect(find.text('Add links'), findsOneWidget);
    expect(find.byTooltip('Add links'), findsNothing);
  });

  testWidgets('when tight it becomes a round icon with a tooltip', (
    tester,
  ) async {
    await _pump(tester, 60);

    expect(find.text('Add links'), findsNothing);
    expect(find.byTooltip('Add links'), findsOneWidget);
    expect(tester.getSize(find.byType(CompactPillButton)), const Size(40, 40));
    expect(tester.takeException(), isNull);
  });
}
