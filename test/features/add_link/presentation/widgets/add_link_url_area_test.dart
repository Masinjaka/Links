import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/features/add_link/presentation/widget/add_link_url_area.dart';

const _chip = ValueKey('add-link-domain-chip');
const _field = Key('add-link-url-text-field');

void main() {
  Future<void> pump(
    WidgetTester tester, {
    required bool resolved,
    String? error,
  }) async {
    final controller = TextEditingController(text: 'https://www.example.com/a');
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AddLinkUrlArea(
            controller: controller,
            onChanged: (_) {},
            resolved: resolved,
            errorText: error,
          ),
        ),
      ),
    );
  }

  testWidgets('a field until the address is a link', (tester) async {
    await pump(tester, resolved: false);

    expect(find.byKey(_field), findsOneWidget);
    expect(find.byKey(_chip), findsNothing);
  });

  testWidgets('a link collapses to its domain chip', (tester) async {
    await pump(tester, resolved: true);

    expect(find.byKey(_field), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(_chip),
        matching: find.text('example.com'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('tapping the chip edits the address', (tester) async {
    await pump(tester, resolved: true);

    await tester.tap(find.byKey(_chip));
    await tester.pumpAndSettle();

    final field = tester.widget<TextField>(find.byKey(_field));
    expect(field.focusNode?.hasFocus, isTrue);
    expect(find.byKey(_chip), findsNothing);
  });

  testWidgets('an error keeps the field open with its message', (tester) async {
    await pump(tester, resolved: true, error: 'Enter a full link');

    expect(find.byKey(_field), findsOneWidget);
    expect(find.text('Enter a full link'), findsOneWidget);
  });
}
