import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/features/add_link/presentation/widget/add_link_paste_card.dart';

void main() {
  Future<List<String>> pasteWith(WidgetTester tester, String? text) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async =>
          call.method == 'Clipboard.getData' ? {'text': text} : null,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    final pasted = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: AddLinkPasteCard(onPasted: pasted.add)),
      ),
    );
    await tester.tap(find.byKey(const Key('add-link-paste-button')));
    await tester.pump();
    return pasted;
  }

  testWidgets('pastes a link from the clipboard', (tester) async {
    final pasted = await pasteWith(tester, '  https://example.com/a  ');

    expect(pasted, ['https://example.com/a']);
    expect(find.byKey(const Key('add-link-paste-message')), findsNothing);
  });

  testWidgets('says so when the clipboard has no link', (tester) async {
    final pasted = await pasteWith(tester, 'just some words');

    expect(pasted, isEmpty);
    expect(find.text('No link to paste'), findsOneWidget);
  });

  testWidgets('shows the invitation and the paste action', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: AddLinkPasteCard(onPasted: (_) {})),
      ),
    );

    expect(find.text('Paste a link'), findsOneWidget);
    expect(find.text('Paste'), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const Key('add-link-paste-card'))).height,
      AddLinkPasteCard.height,
    );
  });
}
