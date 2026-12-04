import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/features/feed/presentation/widgets/feed_search_strip.dart';
import 'package:linkvault/l10n/app_localizations.dart';

void main() {
  Widget host(String? query, ValueChanged<String> onChanged) => MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: FeedSearchStrip(query: query, onChanged: onChanged),
    ),
  );

  testWidgets('the clear button empties the search', (tester) async {
    final changes = <String>[];
    await tester.pumpWidget(host(null, changes.add));
    expect(find.byKey(const Key('feed-search-clear')), findsNothing);

    await tester.enterText(find.byType(TextField), 'flutter');
    await tester.pump();
    await tester.tap(find.byKey(const Key('feed-search-clear')));
    await tester.pump();

    expect(changes, ['flutter', '']);
    expect(find.text('flutter'), findsNothing);
    expect(find.byKey(const Key('feed-search-clear')), findsNothing);
  });

  testWidgets('the field follows a query cleared elsewhere', (tester) async {
    await tester.pumpWidget(host('flutter', (_) {}));
    expect(find.text('flutter'), findsOneWidget);

    await tester.pumpWidget(host('', (_) {}));

    expect(find.text('flutter'), findsNothing);
  });
}
