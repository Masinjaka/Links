import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/features/feed/presentation/widgets/link_cover_fallback.dart';

void main() {
  Future<void> pumpCover(WidgetTester tester, Size size) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox.fromSize(
              size: size,
              child: const LinkCoverFallback(domain: 'www.example-domain.com'),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('shows the domain without www on a full-size cover', (
    tester,
  ) async {
    await pumpCover(tester, const Size(320, 180));

    expect(find.text('example-domain.com'), findsOneWidget);
    expect(find.text('E'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('scales down without overflowing on a collapsing card', (
    tester,
  ) async {
    for (final height in [60.0, 30.0, 8.0, 0.0]) {
      await pumpCover(tester, Size(320, height));
      expect(tester.takeException(), isNull, reason: 'height $height');
    }
  });

  testWidgets('keeps a long domain on one line in a narrow cover', (
    tester,
  ) async {
    await pumpCover(tester, const Size(60, 180));

    expect(tester.takeException(), isNull);
  });
}
