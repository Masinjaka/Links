import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/features/collections/presentation/widget/collection_icon_choice.dart';
import 'package:linkvault/features/collections/presentation/widget/collection_icon_rail.dart';

void main() {
  Future<List<String>> pump(
    WidgetTester tester,
    String selected, {
    VoidCallback? onMore,
  }) async {
    final chosen = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 340,
            child: CollectionIconRail(
              selectedIconKey: selected,
              onSelected: chosen.add,
              onMore: onMore ?? () {},
            ),
          ),
        ),
      ),
    );
    return chosen;
  }

  List<CollectionIconChoice> choices(WidgetTester tester) => tester
      .widgetList<CollectionIconChoice>(find.byType(CollectionIconChoice))
      .toList();

  testWidgets('quick icons with the chosen one ringed', (tester) async {
    final chosen = await pump(tester, 'terminal');

    expect(choices(tester).map((choice) => choice.iconKey), [
      ...CollectionIconRail.quickKeys,
    ]);
    expect(
      choices(tester).where((choice) => choice.selected).single.iconKey,
      'terminal',
    );

    await tester.tap(
      find.byKey(const ValueKey('collection-icon-choice-palette')),
    );
    expect(chosen, ['palette']);
  });

  testWidgets('an icon picked from the full list leads the row', (
    tester,
  ) async {
    await pump(tester, 'coffee');

    final keys = choices(tester).map((choice) => choice.iconKey).toList();
    expect(keys.first, 'coffee');
    expect(keys, hasLength(CollectionIconRail.quickKeys.length));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the last button opens every icon', (tester) async {
    var more = 0;
    await pump(tester, 'folder', onMore: () => more++);

    await tester.tap(find.byKey(const Key('collection-icon-selector')));

    expect(more, 1);
    expect(find.byTooltip('More icons'), findsOneWidget);
  });
}
