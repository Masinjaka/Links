import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/features/collections/presentation/widget/collection_view_toggle.dart';
import 'package:linkvault/features/collections/presentation/widget/focus_collection_card.dart';

import '../../../../support/linkvault_test_harness.dart';

Future<void> _openFirstCollection(WidgetTester tester, double width) async {
  tester.view.physicalSize = Size(width, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpLinkVault('/collections');
  await tester.tap(find.byType(FocusCollectionCard).first);
  await tester.pumpAndSettle();
}

/// The board / list switch sits at the end of Add links' row, as tall as
/// its buttons and lined up with ••• above it.
void main() {
  for (final width in [375.0, 393.0, 430.0]) {
    testWidgets('the view switch shares the button row at $width', (
      tester,
    ) async {
      await _openFirstCollection(tester, width);

      final add = find.byKey(const Key('collection-details-add-link'));
      // The Collections header has its own switch behind the sheet.
      final toggle = find.descendant(
        of: find.byKey(const Key('collection-details-sheet-surface')),
        matching: find.byType(CollectionViewToggle),
      );
      expect(tester.getCenter(toggle).dy, tester.getCenter(add).dy);
      expect(tester.getSize(toggle).height, 40);
      final options = find.byKey(const Key('collection-options-button'));
      expect(
        tester.getTopRight(toggle).dx,
        moreOrLessEquals(tester.getTopRight(options).dx),
      );
      expect(tester.takeException(), isNull);
    });
  }
}
