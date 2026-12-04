import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/features/feed/presentation/widgets/feed_empty_state.dart';
import 'package:linkvault/features/feed/provider/feed_filter_providers.dart';
import 'package:linkvault/features/feed/provider/feed_providers.dart';
import 'package:linkvault/l10n/app_localizations.dart';

void main() {
  Future<ProviderContainer> pumpEmptyState(WidgetTester tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: FeedEmptyState()),
        ),
      ),
    );
    return container;
  }

  testWidgets('a search without results offers to clear it', (tester) async {
    final container = await pumpEmptyState(tester);
    container.read(feedSearchQueryProvider.notifier).update('zzqx');
    container.read(selectedFeedFilterProvider.notifier).select(inboxFilter);
    container.read(advancedFeedFilterStateProvider.notifier).setBroken(true);
    await tester.pump();

    expect(find.text('No links match.'), findsOneWidget);
    expect(find.text('No links yet.'), findsNothing);

    await tester.tap(find.byKey(const Key('feed-clear-filters')));
    await tester.pump();

    expect(container.read(feedSearchQueryProvider), isEmpty);
    expect(container.read(selectedFeedFilterProvider), allAssetsFilter);
    expect(container.read(advancedFeedFilterStateProvider).activeCount, 0);
    expect(find.text('No links yet.'), findsOneWidget);
  });

  testWidgets('an empty library has nothing to clear', (tester) async {
    await pumpEmptyState(tester);

    expect(find.text('No links yet.'), findsOneWidget);
    expect(find.byKey(const Key('feed-clear-filters')), findsNothing);
  });
}
