import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/features/collections/presentation/widget/collection_grid_tile.dart';
import 'package:linkvault/features/collections/presentation/widget/collections_focus_carousel.dart';
import 'package:linkvault/features/collections/presentation/widget/collections_grid.dart';

import '../../../../support/linkvault_test_harness.dart';

/// Test glyphs are wider than real ones: the header controls need [width].
Future<void> _openCollections(WidgetTester tester, {double width = 390}) async {
  tester.view.physicalSize = Size(width, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpLinkVault('/collections');
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Collections open as the list and switch to a grid', (
    tester,
  ) async {
    await _openCollections(tester);

    expect(find.byType(CollectionsFocusCarousel), findsOneWidget);
    expect(find.byType(CollectionsGrid), findsNothing);

    await tester.tap(find.byKey(const Key('collections-page-view-board')));
    await tester.pumpAndSettle();
    expect(find.byType(CollectionsGrid), findsOneWidget);
    expect(find.byType(CollectionGridTile), findsWidgets);
    expect(find.byType(CollectionsFocusCarousel), findsNothing);

    await tester.tap(find.byKey(const Key('collections-page-view-list')));
    await tester.pumpAndSettle();
    expect(find.byType(CollectionsFocusCarousel), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('holding a grid tile starts selecting collections', (
    tester,
  ) async {
    await _openCollections(tester, width: 800);
    await tester.tap(find.byKey(const Key('collections-page-view-board')));
    await tester.pumpAndSettle();

    await tester.longPress(find.byType(CollectionGridTile).first);
    await tester.pumpAndSettle();

    // Selection replaces the header's search, sort and view switch.
    expect(find.byKey(const Key('collections-page-view-board')), findsNothing);
    expect(find.byType(CollectionsGrid), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
