import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/features/collections/presentation/widget/collection_link_shortlist.dart';
import 'package:linkvault/features/collections/presentation/widget/collection_link_shortlist_card.dart';
import 'package:linkvault/features/feed/repository/link_entities.dart';

import '../../../../support/linkvault_test_harness.dart';

List<LinkWithTags> _links(int count) => [
  for (var id = 1; id <= count; id++)
    LinkWithTags(
      link: primaryLink.link.copyWith(id: id),
      preview: null,
      tags: const [],
    ),
];

Future<Set<int>> _pump(
  WidgetTester tester,
  List<LinkWithTags> links, {
  double width = 360,
}) async {
  final picked = <int>{};
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: width,
            child: StatefulBuilder(
              builder: (context, setState) => CollectionLinkShortlist(
                links: links,
                pickedIds: picked,
                onToggle: (id) => setState(() {
                  if (!picked.remove(id)) picked.add(id);
                }),
                onPicked: (_) {},
              ),
            ),
          ),
        ),
      ),
    ),
  );
  return picked;
}

void main() {
  testWidgets('tapping a card picks it and marks it', (tester) async {
    final picked = await _pump(tester, [primaryLink]);
    final card = find.byKey(
      ValueKey('collection-shortlist-link-${primaryLink.link.id}'),
    );
    expect(find.byIcon(Icons.check_rounded), findsNothing);

    await tester.tap(card);
    await tester.pump();
    expect(picked, {primaryLink.link.id});
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);

    await tester.tap(card);
    await tester.pump();
    expect(picked, isEmpty);
  });

  testWidgets('shows two large cards and a more button on a phone', (
    tester,
  ) async {
    await _pump(tester, _links(8));

    expect(find.byType(CollectionLinkShortlistCard), findsNWidgets(2));
    expect(find.byKey(const Key('collection-shortlist-more')), findsOneWidget);
  });

  testWidgets('fits three cards when there is room', (tester) async {
    await _pump(tester, _links(8), width: 480);

    expect(find.byType(CollectionLinkShortlistCard), findsNWidgets(3));
  });

  testWidgets('no more button when every link is shown', (tester) async {
    await _pump(tester, _links(2));

    expect(find.byType(CollectionLinkShortlistCard), findsNWidgets(2));
    expect(find.byKey(const Key('collection-shortlist-more')), findsNothing);
  });
}
