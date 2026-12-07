import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/features/link_details/presentation/widget/page_scrolled_text.dart';

final _longTitle = List.filled(40, 'A long Facebook video title').join(' ');

Future<ScrollController> _pump(
  WidgetTester tester, {
  required bool wrap,
}) async {
  final page = ScrollController();
  addTearDown(page.dispose);
  final field = TextField(
    key: const Key('title'),
    controller: TextEditingController(text: _longTitle),
    maxLines: 5,
  );
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: ListView(
          controller: page,
          children: [
            wrap ? PageScrolledText(child: field) : field,
            const SizedBox(height: 2000),
          ],
        ),
      ),
    ),
  );
  return page;
}

void main() {
  testWidgets('a drag on a long title scrolls the page', (tester) async {
    final page = await _pump(tester, wrap: true);
    await tester.drag(find.byKey(const Key('title')), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(page.offset, greaterThan(100));
  });

  testWidgets('without it, the title keeps the drag for itself', (
    tester,
  ) async {
    final page = await _pump(tester, wrap: false);
    await tester.drag(find.byKey(const Key('title')), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(page.offset, lessThan(100));
  });
}
