import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/features/collections/presentation/widget/collection_links_board.dart';
import 'package:linkvault/features/feed/presentation/widgets/feed_links_carousel.dart';

import '../../../../support/linkvault_test_harness.dart';

/// Test glyphs are wider than real ones: selection controls need [width].
Future<void> _openLinks(WidgetTester tester, {double width = 390}) async {
  tester.view.physicalSize = Size(width, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpLinkVault('/');
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the Links tab opens as the list and switches to a board', (
    tester,
  ) async {
    await _openLinks(tester);

    expect(find.byType(FeedLinksCarousel), findsOneWidget);
    expect(find.byType(CollectionLinksBoard), findsNothing);

    await tester.tap(find.byKey(const Key('collection-view-board')));
    await tester.pumpAndSettle();
    expect(find.byType(CollectionLinksBoard), findsOneWidget);
    expect(find.byType(FeedLinksCarousel), findsNothing);
    expect(
      find.byKey(const ValueKey('collection-detail-link-1')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('collection-view-list')));
    await tester.pumpAndSettle();
    expect(find.byType(FeedLinksCarousel), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('holding a board tile starts selecting links', (tester) async {
    await _openLinks(tester, width: 600);
    await tester.tap(find.byKey(const Key('collection-view-board')));
    await tester.pumpAndSettle();

    await tester.longPress(
      find.byKey(const ValueKey('collection-detail-link-1')),
    );
    await tester.pumpAndSettle();

    // Selection replaces the header's search, sort and view switch.
    expect(find.byKey(const Key('collection-view-board')), findsNothing);
    expect(find.byType(CollectionLinksBoard), findsOneWidget);
  });
}
