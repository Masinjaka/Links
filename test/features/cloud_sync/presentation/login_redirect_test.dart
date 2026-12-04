import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../support/login_page_harness.dart';

void main() {
  testWidgets('a valid code returns to the settings page', (tester) async {
    final controller = await pumpLoginPage(tester);
    await tester.enterText(find.byType(TextFormField), 'reader@example.com');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '123456');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(controller.user, isNotNull);
    expect(find.text(settingsMarker), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
  });
}
