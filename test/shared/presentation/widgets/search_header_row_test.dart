import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/shared/presentation/widgets/search_header_row.dart';

const _titleKey = Key('page-title');
const _fieldKey = Key('search-field');

Widget _host({bool searchActive = false, double titleWidth = 90}) {
  return MaterialApp(
    home: Scaffold(
      body: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: 368,
          child: SearchHeaderRow(
            title: SizedBox(key: _titleKey, width: titleWidth, height: 44),
            searchActive: searchActive,
            action: const SizedBox.square(dimension: 44),
            search: (context, focusNode) =>
                TextField(key: _fieldKey, focusNode: focusNode),
          ),
        ),
      ),
    ),
  );
}

double _searchWidth(WidgetTester tester) {
  final box = find.ancestor(
    of: find.byKey(_fieldKey),
    matching: find.byType(ClipRRect),
  );
  return tester.getSize(box.first).width;
}

/// Horizontal position relative to the row's left edge.
double _x(WidgetTester tester, Offset point) =>
    point.dx - tester.getTopLeft(find.byType(SearchHeaderRow)).dx;

bool _focused(WidgetTester tester) =>
    tester.widget<TextField>(find.byKey(_fieldKey)).focusNode!.hasFocus;

void main() {
  testWidgets('search starts as a round button beside the title', (
    tester,
  ) async {
    await tester.pumpWidget(_host());

    expect(_searchWidth(tester), 44);
    expect(_x(tester, tester.getTopLeft(find.byKey(_titleKey))), 0);
  });

  testWidgets('tapping the button opens the field and pushes the title', (
    tester,
  ) async {
    await tester.pumpWidget(_host());
    await tester.tap(find.byKey(const Key('search-header-open')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 160));

    final halfway = _searchWidth(tester);
    expect(halfway, greaterThan(44));
    expect(_x(tester, tester.getTopLeft(find.byKey(_titleKey))), lessThan(0));

    await tester.pumpAndSettle();
    expect(_focused(tester), isTrue);
    expect(_searchWidth(tester), 368 - 44 - 10);
    expect(_x(tester, tester.getTopRight(find.byKey(_titleKey))), lessThan(0));
  });

  testWidgets('an empty search closes again when it loses focus', (
    tester,
  ) async {
    await tester.pumpWidget(_host());
    await tester.tap(find.byKey(const Key('search-header-open')));
    await tester.pumpAndSettle();

    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();

    expect(_searchWidth(tester), 44);
    expect(_x(tester, tester.getTopLeft(find.byKey(_titleKey))), 0);
  });

  testWidgets('an applied search keeps the field open', (tester) async {
    await tester.pumpWidget(_host(searchActive: true));

    expect(_searchWidth(tester), 368 - 44 - 10);
    expect(find.byKey(const Key('search-header-open')), findsNothing);
  });

  testWidgets('a long title scales down instead of overflowing', (
    tester,
  ) async {
    await tester.pumpWidget(_host(titleWidth: 600));

    final title = tester.getRect(find.byKey(_titleKey));
    expect(
      _x(tester, title.topRight),
      lessThanOrEqualTo(368 - 44 - 10 - 44 - 12 + .1),
    );
    expect(tester.takeException(), isNull);
  });
}
