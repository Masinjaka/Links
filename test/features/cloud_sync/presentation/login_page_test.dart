import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linkvault/shared/presentation/widgets/compact_pill_button.dart';

import '../support/login_page_harness.dart';

void main() {
  testWidgets('email and sign-in code remain accessible above keyboard', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 720);
    addTearDown(tester.view.reset);
    final controller = await pumpLoginPage(tester);
    final email = find.byType(TextFormField);
    await tester.enterText(email, 'reader@example.com');
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();
    expect(tester.getBottomLeft(email).dy, lessThanOrEqualTo(420));
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    final code = find.byType(TextField);
    expect(code, findsOneWidget);
    await tester.ensureVisible(code);
    final submit = find.widgetWithText(CompactPillButton, 'Sign in');
    await tester.enterText(code, '123');
    await tester.pump();
    expect(tester.widget<CompactPillButton>(submit).onPressed, isNull);
    await tester.enterText(code, '12 34-56');
    await tester.pump();
    expect(tester.widget<TextField>(code).controller!.text, '123456');
    for (var index = 0; index < 6; index++) {
      final slot = find.byKey(ValueKey('otp-slot-$index'));
      expect(
        find.descendant(of: slot, matching: find.text('${index + 1}')),
        findsOneWidget,
      );
    }
    expect(tester.getCenter(code).dy, lessThan(420));
    expect(find.text('Send a new code'), findsOneWidget);
    expect(controller.user, isNull);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(controller.user, isNotNull);
  });
}
