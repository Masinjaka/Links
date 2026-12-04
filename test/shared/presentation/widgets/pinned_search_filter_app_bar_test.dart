import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/shared/presentation/widgets/pinned_search_filter_app_bar.dart';

void main() {
  testWidgets('search and filters remain pinned while content scrolls', (
    tester,
  ) async {
    const titleKey = Key('page-title');
    const searchKey = Key('search-control');
    const filtersKey = Key('filter-controls');

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              PinnedSearchFilterAppBar(
                title: const SizedBox(key: titleKey, width: 90, height: 44),
                search: (context, focusNode) =>
                    Container(key: searchKey, height: 44, color: Colors.white),
                filters: Container(
                  key: filtersKey,
                  height: 30,
                  color: Colors.grey,
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 1600)),
            ],
          ),
        ),
      ),
    );

    final title = tester.getRect(find.byKey(titleKey));
    final search = tester.getRect(find.byKey(searchKey));
    expect(search.center.dy, closeTo(title.center.dy, .1));
    expect(search.left, greaterThan(title.right));
    expect(
      tester
          .widget<BackdropFilter>(
            find.byKey(const Key('pinned-header-backdrop')),
          )
          .enabled,
      isFalse,
    );

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pumpAndSettle();
    final pinnedSearchTop = tester.getTopLeft(find.byKey(searchKey)).dy;
    final pinnedFiltersTop = tester.getTopLeft(find.byKey(filtersKey)).dy;
    final backdrop = tester.widget<BackdropFilter>(
      find.byKey(const Key('pinned-header-backdrop')),
    );
    final surface = tester.widget<AnimatedContainer>(
      find.byKey(const Key('pinned-header-surface')),
    );
    final decoration = surface.decoration! as BoxDecoration;

    expect(backdrop.enabled, isTrue);
    expect(decoration.color!.a, lessThan(1));
    expect(decoration.border, isNull);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(find.byKey(searchKey)).dy,
      closeTo(pinnedSearchTop, 0.1),
    );
    expect(
      tester.getTopLeft(find.byKey(filtersKey)).dy,
      closeTo(pinnedFiltersTop, 0.1),
    );
  });
}
