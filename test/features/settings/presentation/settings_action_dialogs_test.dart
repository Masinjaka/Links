import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linkvault/shared/presentation/widgets/compact_pill_button.dart';

import '../../../support/linkvault_test_harness.dart';

/// Erase data and the CSV tiles sit below the fold on the test screen.
Future<void> _scrollToBottom(WidgetTester tester) {
  return tester.scrollUntilVisible(
    find.byKey(const Key('settings-erase-data-row')),
    200,
    scrollable: find.byType(Scrollable).first,
  );
}

void main() {
  testWidgets('erase data requires confirmation and executes once', (
    tester,
  ) async {
    await tester.pumpLinkVault('/settings');
    await _scrollToBottom(tester);

    await tester.tap(find.byKey(const Key('settings-erase-data-row')));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    expect(find.byKey(const Key('library-action-dialog')), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text('Cancel'), findsOneWidget);
    expect(find.text('Erase data'), findsNWidgets(2));
    expect(find.byType(CompactPillButton), findsNWidgets(2));
    expect(
      tester
          .getSize(find.byKey(const Key('library-action-dialog-content')))
          .height,
      lessThanOrEqualTo(300),
    );
    expect(
      tester.getSize(find.widgetWithText(CompactPillButton, 'Cancel')).height,
      40,
    );
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(settingsEraseCount, 0);

    await tester.tap(find.byKey(const Key('settings-erase-data-row')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-erase-data')));
    await tester.pumpAndSettle();
    expect(settingsEraseCount, 1);
    expect(find.text('All data erased'), findsOneWidget);
  });

  testWidgets('CSV export saves a file alongside the import action', (
    tester,
  ) async {
    await tester.pumpLinkVault('/settings');
    await _scrollToBottom(tester);

    expect(find.byKey(const Key('settings-import-row')), findsOneWidget);
    await tester.tap(find.byKey(const Key('settings-export-row')));
    await tester.pumpAndSettle();
    expect(lastSavedCsv, 'url,title,description,tags,is_archived');
  });
}
