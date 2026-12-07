import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/features/collections/presentation/widget/focus_collection_card.dart';
import 'package:linkvault/features/feed/presentation/widgets/focus_link_card.dart';
import 'package:linkvault/shared/presentation/widgets/library_bottom_sheet.dart';

import '../../../../support/linkvault_test_harness.dart';

void main() {
  testWidgets('feed card opens the redesigned link details sheet', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpLinkVault('/');

    await tester.tap(find.byType(FocusLinkCard).first);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('link-details-sheet-surface')), findsOneWidget);
    expect(find.text('LINK DETAILS'), findsNothing);
    expect(find.byKey(const Key('link-details-title-field')), findsOneWidget);
    expect(find.byKey(const Key('ai-summary-section')), findsOneWidget);
    expect(find.byKey(const Key('link-details-domain')), findsOneWidget);
    expect(find.byKey(const Key('link-details-collection')), findsOneWidget);
    for (final action in ['favourite', 'pin', 'share', 'archive']) {
      expect(
        find.byKey(ValueKey('link-details-action-$action')),
        findsOneWidget,
      );
    }
    expect(find.byKey(const Key('link-details-add-tag')), findsOneWidget);
    expect(find.text('Note'), findsOneWidget);
    expect(find.byKey(const Key('link-details-note')), findsOneWidget);
    expect(find.text('Open link'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('three-dot action opens the link options sheet', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpLinkVault('/');

    await tester.tap(find.byType(FocusLinkCard).first);
    await tester.pumpAndSettle();
    final options = find.byKey(const Key('link-options-button'));
    await tester.ensureVisible(options);
    await tester.pumpAndSettle();
    await tester.tap(options);
    await tester.pumpAndSettle();

    final optionsSheet = find.byKey(const Key('link-options-sheet'));
    expect(optionsSheet, findsOneWidget);
    expect(find.byType(LibraryBottomSheetSurface), findsOneWidget);
    for (final label in [
      'Share',
      'Mark as favorite',
      'Pin',
      'Archive',
      'Delete',
    ]) {
      expect(
        find.descendant(of: optionsSheet, matching: find.text(label)),
        findsOneWidget,
      );
    }
  });

  testWidgets('collection links use the same link-details sheet inset', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const surfaceKey = Key('link-details-sheet-surface');

    await tester.pumpLinkVault('/');
    await tester.tap(find.byType(FocusLinkCard).first);
    await tester.pumpAndSettle();
    final feedSheetTop = tester.getTopLeft(find.byKey(surfaceKey)).dy;
    await tester.drag(
      find.byKey(const Key('sheet-grab-handle')).last,
      const Offset(0, 700),
    );
    await tester.pumpAndSettle();

    await tester.pumpLinkVault('/collections');
    await tester.tap(find.byType(FocusCollectionCard).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('collection-detail-link-1')));
    await tester.pumpAndSettle();

    final collectionSheet = find.byKey(surfaceKey);
    expect(collectionSheet, findsOneWidget);
    expect(tester.getTopLeft(collectionSheet).dy, feedSheetTop);
    expect(find.text('LINK DETAILS'), findsNothing);
  });
}
