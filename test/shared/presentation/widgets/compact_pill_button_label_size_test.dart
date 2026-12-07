import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/shared/presentation/widgets/compact_pill_button.dart';

double _labelSize(WidgetTester tester, String label) =>
    tester.widget<Text>(find.text(label)).style!.fontSize!;

void main() {
  testWidgets('label keeps platform sizes whatever the pill height', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              CompactPillButton(label: 'Small', height: 36, onPressed: () {}),
              CompactPillButton(label: 'Large', height: 52, onPressed: () {}),
            ],
          ),
        ),
      ),
    );

    expect(_labelSize(tester, 'Small'), 14);
    expect(_labelSize(tester, 'Large'), 16);
  });
}
