import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/shared/presentation/widgets/frosted_pill.dart';

void main() {
  testWidgets('pill is translucent ink and reports taps', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: FrostedPill(
            strength: 1.5,
            onTap: () => taps++,
            child: const Text('Choice'),
          ),
        ),
      ),
    );

    final material = tester.widget<Material>(
      find.descendant(
        of: find.byType(FrostedPill),
        matching: find.byType(Material),
      ),
    );
    expect(material.color!.a, closeTo(.12, .001));
    expect(tester.getSize(find.byType(FrostedPill)).height, 48);

    await tester.tap(find.text('Choice'));
    expect(taps, 1);
  });

  testWidgets('equal width and height make a round button', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: FrostedPill(
            width: 44,
            height: 44,
            tooltip: 'More',
            child: Icon(Icons.more_horiz),
          ),
        ),
      ),
    );

    expect(tester.getSize(find.byType(FrostedPill)), const Size(44, 44));
    expect(find.byTooltip('More'), findsOneWidget);
  });
}
