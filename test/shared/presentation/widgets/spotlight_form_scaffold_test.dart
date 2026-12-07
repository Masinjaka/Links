import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/shared/presentation/widgets/spotlight_form_scaffold.dart';
import 'package:linkvault/shared/presentation/widgets/spotlight_surface.dart';

void main() {
  testWidgets('bottom action stays put while the form scrolls', (tester) async {
    const actionKey = Key('bottom-action');
    await tester.pumpWidget(
      const MaterialApp(
        home: SpotlightFormScaffold(
          bottomAction: SizedBox(key: actionKey, height: 52),
          children: [SizedBox(height: 1400)],
        ),
      ),
    );

    final initialTop = tester.getTopLeft(find.byKey(actionKey)).dy;
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(find.byKey(actionKey)).dy, initialTop);
  });

  testWidgets('sheet mode puts the form on a keyed, rounded surface', (
    tester,
  ) async {
    const surfaceKey = Key('surface');
    await tester.pumpWidget(
      const MaterialApp(
        home: SpotlightFormScaffold(
          sheetMode: true,
          surfaceKey: surfaceKey,
          bottomAction: SizedBox(height: 52),
          children: [SizedBox(height: 40)],
        ),
      ),
    );

    final surface = tester.widget<SpotlightSurface>(find.byKey(surfaceKey));
    expect(
      surface.borderRadius,
      const BorderRadius.vertical(top: Radius.circular(24)),
    );
    // A sheet brings no page scaffold of its own.
    expect(find.byType(Scaffold), findsNothing);
  });
}
