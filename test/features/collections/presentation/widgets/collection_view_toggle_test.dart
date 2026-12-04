import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/features/collections/presentation/widget/focus_collection_card.dart';

import '../../../../support/linkvault_test_harness.dart';

Future<void> _openFirstCollection(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpLinkVault('/collections');
  await tester.tap(find.byType(FocusCollectionCard).first);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a collection opens as a board and switches to the list', (
    tester,
  ) async {
    await _openFirstCollection(tester);

    expect(find.byKey(const Key('collection-links-board')), findsOneWidget);
    expect(find.byKey(const Key('collection-links-list')), findsNothing);

    await tester.tap(find.byKey(const Key('collection-view-list')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('collection-links-list')), findsOneWidget);
    expect(find.byKey(const Key('collection-links-board')), findsNothing);
    expect(
      find.byKey(const ValueKey('collection-detail-link-1')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('collection-view-board')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('collection-links-board')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('holding a board tile starts selecting links', (tester) async {
    await _openFirstCollection(tester);

    await tester.longPress(
      find.byKey(const ValueKey('collection-detail-link-1')),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('collection-link-select-all')), findsOneWidget);
    expect(find.byKey(const Key('collection-details-add-link')), findsNothing);
    expect(find.byKey(const Key('selection-action-0')), findsOneWidget);
  });
}
