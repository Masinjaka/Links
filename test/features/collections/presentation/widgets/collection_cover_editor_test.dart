import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/features/collections/presentation/widget/collection_cover_editor.dart';
import 'package:linkvault/features/collections/presentation/widget/collection_mosaic.dart';

void main() {
  Future<TextEditingController> pump(
    WidgetTester tester, {
    String? tag,
    int count = 0,
    VoidCallback? onChooseTag,
  }) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CollectionCoverEditor(
            titleController: controller,
            iconKey: 'bookmark',
            imageUrls: const [],
            linkCount: count,
            tag: tag,
            onChooseTag: onChooseTag ?? () {},
          ),
        ),
      ),
    );
    return controller;
  }

  testWidgets('a blank cover shows its icon and asks for a name', (
    tester,
  ) async {
    await pump(tester);

    expect(find.byType(CollectionMosaic), findsOneWidget);
    expect(find.byIcon(Icons.bookmark_rounded), findsOneWidget);
    expect(find.text('Name your collection'), findsOneWidget);
    expect(find.text('0 links'), findsOneWidget);
    expect(find.text('Tag'), findsOneWidget);
  });

  testWidgets('the name is typed straight onto the cover', (tester) async {
    final controller = await pump(tester, count: 3, tag: 'READING');

    await tester.enterText(
      find.byKey(const Key('collection-name-field')),
      'Weekend reads',
    );

    expect(controller.text, 'Weekend reads');
    expect(find.text('3 links'), findsOneWidget);
    expect(find.text('Reading'), findsOneWidget);
  });

  testWidgets('the tag pill opens the tag picker', (tester) async {
    var opened = 0;
    await pump(tester, onChooseTag: () => opened++);

    await tester.tap(find.byKey(const Key('collection-tag-picker-button')));

    expect(opened, 1);
  });
}
