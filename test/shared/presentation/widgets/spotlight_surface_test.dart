import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/shared/presentation/widgets/spotlight_surface.dart';

void main() {
  testWidgets('the surface is the plain page colour, with no gradient', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: const SpotlightSurface(child: SizedBox.expand()),
      ),
    );

    final material = tester.widget<Material>(
      find.descendant(
        of: find.byType(SpotlightSurface),
        matching: find.byType(Material),
      ),
    );
    expect(
      material.color,
      LinkVaultThemeTokens.background(
        tester.element(find.byType(SpotlightSurface)),
      ),
    );
    final gradients = tester
        .widgetList<DecoratedBox>(
          find.descendant(
            of: find.byType(SpotlightSurface),
            matching: find.byType(DecoratedBox),
          ),
        )
        .where((box) => (box.decoration as BoxDecoration?)?.gradient != null);
    expect(gradients, isEmpty);
  });
}
