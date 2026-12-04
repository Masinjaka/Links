import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/features/add_link/presentation/widget/add_link_body.dart';

void main() {
  final controllers = <TextEditingController>[];

  TextEditingController controller() {
    final value = TextEditingController();
    controllers.add(value);
    return value;
  }

  tearDown(() {
    for (final value in controllers) {
      value.dispose();
    }
    controllers.clear();
  });

  Widget body(String urlDraft, {String? urlError}) => MaterialApp(
    home: AddLinkBody(
      isEditing: false,
      isSaving: false,
      urlController: controller(),
      tagController: controller(),
      noteController: controller(),
      urlDraft: urlDraft,
      urlError: urlError,
      preview: const AsyncLoading(),
      availableTags: const [],
      selectedTags: const {},
      collections: const [],
      selectedCollectionId: null,
      onBack: () {},
      onUrlChanged: (_) {},
      onAddTag: (_) {},
      onToggleTag: (_) {},
      onCollectionSelected: (_) {},
      onSave: () {},
    ),
  );

  testWidgets('text that is not a link gets no preview', (tester) async {
    await tester.pumpWidget(body('hello'));

    expect(find.byKey(const Key('add-link-metadata-card')), findsNothing);
    expect(find.byKey(const Key('add-link-url-error')), findsNothing);
  });

  testWidgets('a link gets a preview', (tester) async {
    await tester.pumpWidget(body('example.com'));

    expect(find.byKey(const Key('add-link-metadata-card')), findsOneWidget);
  });

  testWidgets('the url error shows under the field', (tester) async {
    await tester.pumpWidget(body('hello', urlError: 'Enter a full link'));

    expect(find.text('Enter a full link'), findsOneWidget);
  });
}
