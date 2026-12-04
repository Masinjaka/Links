import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/shared/presentation/widgets/keyboard_aware_sheet.dart';

void main() {
  Future<void> openSheet(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showKeyboardAwareSheet<void>(
              context: context,
              barrierColor: Colors.black26,
              builder: (_) => SizedBox(
                height: 500,
                child: Material(
                  child: ListView(
                    key: const Key('sheet-list'),
                    children: [
                      for (var i = 0; i < 30; i++) ListTile(title: Text('$i')),
                    ],
                  ),
                ),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('pulling the list down past its top closes the sheet', (
    tester,
  ) async {
    await openSheet(tester);
    await tester.drag(
      find.byKey(const Key('sheet-list')),
      const Offset(0, 300),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('sheet-list')), findsNothing);
  });

  testWidgets('scrolling the list up keeps the sheet open', (tester) async {
    await openSheet(tester);
    await tester.drag(
      find.byKey(const Key('sheet-list')),
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('sheet-list')), findsOneWidget);
  });

  testWidgets('dragging the handle down closes the sheet', (tester) async {
    await openSheet(tester);
    expect(find.byKey(const Key('sheet-grab-handle')), findsOneWidget);
    await tester.drag(
      find.byKey(const Key('sheet-grab-handle')),
      const Offset(0, 400),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('sheet-list')), findsNothing);
  });
}
