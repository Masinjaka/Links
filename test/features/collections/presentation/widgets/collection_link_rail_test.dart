import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/features/collections/presentation/widget/collection_link_rail.dart';

import '../../../../support/linkvault_test_harness.dart';

void main() {
  testWidgets('tapping a cover picks it and marks it', (tester) async {
    final picked = <int>{};
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => CollectionLinkRail(
              links: [primaryLink],
              pickedIds: picked,
              onToggle: (id) => setState(() {
                if (!picked.remove(id)) picked.add(id);
              }),
            ),
          ),
        ),
      ),
    );
    final tile = find.byKey(
      ValueKey('collection-rail-link-${primaryLink.link.id}'),
    );
    expect(find.byIcon(Icons.check_rounded), findsNothing);

    await tester.tap(tile);
    await tester.pump();
    expect(picked, {primaryLink.link.id});
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);

    await tester.tap(tile);
    await tester.pump();
    expect(picked, isEmpty);
  });
}
