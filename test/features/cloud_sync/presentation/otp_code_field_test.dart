import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linkvault/features/cloud_sync/presentation/widgets/otp_code_field.dart';

void main() {
  testWidgets('focused code input ignores the page input border theme', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          inputDecorationTheme: const InputDecorationTheme(
            focusedBorder: OutlineInputBorder(),
            filled: true,
          ),
        ),
        home: Scaffold(
          body: OtpCodeField(
            controller: controller,
            label: 'Code',
            readOnly: false,
            onSubmitted: (_) {},
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.binding.focusManager.primaryFocus?.hasFocus, isTrue);
    expect(find.byType(InputDecorator), findsNothing);
  });
}
