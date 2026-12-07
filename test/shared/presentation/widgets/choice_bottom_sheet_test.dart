import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/shared/presentation/widgets/choice_bottom_sheet.dart';

const _options = [
  ChoiceOption(key: Key('pick-a'), value: 'a', label: 'Alpha'),
  ChoiceOption(
    key: Key('pick-b'),
    value: 'b',
    label: 'Beta',
    subtitle: 'The second one',
  ),
];

/// Opens the sheet with 'a' selected; the picked value lands in [result].
Future<void> _open(WidgetTester tester, List<String?> result) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async => result.add(
            await showChoiceSheet<String>(
              context: context,
              title: 'Pick one',
              selected: 'a',
              options: _options,
            ),
          ),
          child: const Text('open'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

bool _isSelected(WidgetTester tester, String key) {
  final semantics = tester.widget<Semantics>(
    find
        .descendant(of: find.byKey(Key(key)), matching: find.byType(Semantics))
        .first,
  );
  return semantics.properties.selected ?? false;
}

void main() {
  testWidgets('lists the title and options with the current one checked', (
    tester,
  ) async {
    await _open(tester, []);

    expect(find.byKey(const Key('choice-bottom-sheet')), findsOneWidget);
    expect(find.text('Pick one'), findsOneWidget);
    expect(find.text('Alpha'), findsOneWidget);
    expect(find.text('The second one'), findsOneWidget);
    expect(_isSelected(tester, 'pick-a'), isTrue);
    expect(_isSelected(tester, 'pick-b'), isFalse);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
  });

  testWidgets('a tap closes the sheet with that value', (tester) async {
    final result = <String?>[];
    await _open(tester, result);

    await tester.tap(find.text('Beta'));
    await tester.pumpAndSettle();

    expect(result, ['b']);
    expect(find.byKey(const Key('choice-bottom-sheet')), findsNothing);
  });
}
