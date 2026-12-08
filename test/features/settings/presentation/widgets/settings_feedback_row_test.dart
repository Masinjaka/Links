import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:linkvault/features/cloud_sync/provider/cloud_sync_providers.dart';
import 'package:linkvault/features/settings/presentation/widgets/settings_account_group.dart';
import 'package:linkvault/l10n/app_localizations.dart';

void main() {
  testWidgets('Send feedback opens the feedback page', (tester) async {
    final router = GoRouter(
      initialLocation: '/settings',
      routes: [
        GoRoute(
          path: '/settings',
          builder: (_, _) => const Scaffold(body: SettingsAccountGroup()),
        ),
        GoRoute(
          path: '/feedback',
          builder: (_, _) => const Text('feedback-marker'),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [cloudSyncProvider.overrideWithValue(null)],
        child: MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final row = find.byKey(const Key('settings-send-feedback'));
    expect(
      find.descendant(of: row, matching: find.text('Send feedback')),
      findsOneWidget,
    );
    await tester.tap(row);
    await tester.pumpAndSettle();

    expect(find.text('feedback-marker'), findsOneWidget);
  });
}
