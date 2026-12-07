import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/features/ai_summary/presentation/widgets/ai_summary_expandable_text.dart';
import 'package:linkvault/l10n/app_localizations.dart';

final _long = List.filled(12, 'A short follow-along core workout.').join(' ');

Future<void> _pump(WidgetTester tester, String text) {
  return tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(
        body: SizedBox(width: 300, child: AiSummaryExpandableText(text)),
      ),
    ),
  );
}

void main() {
  testWidgets('long text stops at three lines with Show more', (tester) async {
    await _pump(tester, _long);

    final text = tester.widget<Text>(find.text(_long));
    expect(text.maxLines, 3);
    expect(find.text('Show more'), findsOneWidget);
  });

  testWidgets('Show more opens the whole text and Show less folds it', (
    tester,
  ) async {
    await _pump(tester, _long);

    await tester.tap(find.text('Show more'));
    await tester.pump();
    expect(find.byType(SelectableText), findsOneWidget);
    expect(find.text('Show less'), findsOneWidget);

    await tester.tap(find.text('Show less'));
    await tester.pump();
    expect(find.byType(SelectableText), findsNothing);
    expect(find.text('Show more'), findsOneWidget);
  });

  testWidgets('short text shows whole, without Show more', (tester) async {
    await _pump(tester, 'Four moves, three rounds.');

    expect(find.byType(SelectableText), findsOneWidget);
    expect(find.text('Show more'), findsNothing);
  });
}
