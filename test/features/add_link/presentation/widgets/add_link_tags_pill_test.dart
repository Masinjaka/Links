import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/features/add_link/presentation/widget/add_link_tags_pill.dart';

void main() {
  Future<void> pump(WidgetTester tester, Set<String> tags) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 170,
              child: AddLinkTagsPill(
                availableTags: const ['NEWS'],
                selectedTags: tags,
                controller: controller,
                onAdd: (_) {},
                onToggle: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('invites tags while there are none', (tester) async {
    await pump(tester, {});

    expect(find.text('Add tags'), findsOneWidget);
  });

  testWidgets('shows the first two tags and how many more', (tester) async {
    await pump(tester, {'NEWS', 'TECH', 'LONG READ'});

    expect(find.text('news'), findsOneWidget);
    expect(find.text('tech'), findsOneWidget);
    expect(find.text('+1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('opens the tag picker', (tester) async {
    await pump(tester, {});

    await tester.tap(find.byKey(const Key('add-link-new-tag-button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('add-link-tags-sheet')), findsOneWidget);
  });
}
