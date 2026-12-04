import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/core/database/app_database.dart';
import 'package:linkvault/features/add_link/presentation/widget/add_link_collection_pill.dart';
import 'package:linkvault/features/collections/repository/collections_repository.dart';

final _work = CollectionWithCount(
  collection: Collection(
    id: 3,
    title: 'WORK_PROJECTS',
    type: 'CUSTOM',
    iconKey: 'terminal',
    tagName: '',
    isFavourite: false,
    isPinned: false,
    isArchived: false,
    createdAt: DateTime(2026),
    updatedAt: DateTime(2026),
  ),
  count: 2,
);

Widget _pill(int? selected) => MaterialApp(
  home: Scaffold(
    body: AddLinkCollectionPill(
      collections: [_work],
      selectedCollectionId: selected,
      onCollectionSelected: (_) {},
    ),
  ),
);

void main() {
  testWidgets('offers to choose a collection when none is set', (tester) async {
    await tester.pumpWidget(_pill(null));

    expect(find.text('No collection'), findsOneWidget);
    expect(find.text('Choose'), findsOneWidget);
    expect(find.byIcon(Icons.folder_rounded), findsOneWidget);
  });

  testWidgets('shows the chosen collection with its icon', (tester) async {
    await tester.pumpWidget(_pill(3));

    expect(find.text('Work projects'), findsOneWidget);
    expect(find.text('Change'), findsOneWidget);
    expect(find.byIcon(Icons.terminal_rounded), findsOneWidget);
  });
}
