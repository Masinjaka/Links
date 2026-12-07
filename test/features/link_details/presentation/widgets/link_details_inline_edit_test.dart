import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/features/feed/presentation/widgets/focus_link_card.dart';

import '../../../../support/linkvault_test_harness.dart';

Future<void> _openFirstLink(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpLinkVault('/');
  await tester.tap(find.byType(FocusLinkCard).first);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('title is edited in place and saved on submit', (tester) async {
    await _openFirstLink(tester);

    final title = find.byKey(const Key('link-details-title-field'));
    await tester.tap(title);
    await tester.enterText(title, 'Renamed in place');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('link-details-sheet-surface')), findsOneWidget);
    expect(lastUpdatedLinkDraft?.title, 'Renamed in place');
  });

  testWidgets('a tag typed in the sheet is saved on submit', (tester) async {
    await _openFirstLink(tester);

    final addTags = find.byKey(const Key('link-details-add-tag'));
    await tester.ensureVisible(addTags);
    await tester.tap(addTags);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('add-link-tags-sheet')), findsOneWidget);

    final field = find.byKey(const Key('add-link-tag-text-field'));
    await tester.enterText(field, 'reading list');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(lastUpdatedLinkDraft?.tags, contains('READING_LIST'));
    await tester.tap(find.byKey(const Key('add-link-tags-done')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('link-details-sheet-surface')), findsOneWidget);
  });

  testWidgets('tapping a tag chip saves the link without that tag', (
    tester,
  ) async {
    await _openFirstLink(tester);

    final chips = find.byWidgetPredicate(
      (widget) =>
          widget.key is ValueKey<String> &&
          (widget.key! as ValueKey<String>).value.startsWith(
            'link-details-remove-tag-',
          ),
    );
    expect(chips, findsWidgets);
    final key = tester.widget(chips.first).key! as ValueKey<String>;
    final tag = key.value.replaceFirst('link-details-remove-tag-', '');

    await tester.ensureVisible(chips.first);
    await tester.tap(chips.first);
    await tester.pumpAndSettle();

    expect(lastUpdatedLinkDraft?.tags, isNot(contains(tag)));
  });

  testWidgets('options sit with the quick actions and no longer offer Edit', (
    tester,
  ) async {
    await _openFirstLink(tester);

    final options = find.byKey(const Key('link-options-button'));
    await tester.ensureVisible(options);
    await tester.pumpAndSettle();
    await tester.tap(options);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('link-options-sheet')), findsOneWidget);
    expect(find.byKey(const ValueKey('link-option-edit')), findsNothing);
  });
}
