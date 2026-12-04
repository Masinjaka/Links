import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/core/database/app_database.dart';
import 'package:linkvault/features/cloud_sync/provider/cloud_sync_providers.dart';
import 'package:linkvault/features/cloud_sync/repository/drift_sync_store.dart';
import 'package:linkvault/features/cloud_sync/service/cloud_sync_controller.dart';
import 'package:linkvault/features/cloud_sync/service/library_sync_engine.dart';
import 'package:linkvault/features/settings/presentation/widgets/settings_sync_status.dart';
import 'package:linkvault/l10n/app_localizations.dart';

import '../../../cloud_sync/support/fake_cloud_auth_repository.dart';
import '../../../cloud_sync/support/memory_cloud_store.dart';

Future<CloudSyncController> _controller({required bool signedIn}) async {
  final db = AppDatabase(NativeDatabase.memory());
  final local = DriftSyncStore(db);
  final controller = CloudSyncController(
    FakeCloudAuthRepository()..signedOut = !signedIn,
    local,
    LibrarySyncEngine(local, MemoryCloudStore()),
    () {},
  );
  addTearDown(db.close);
  addTearDown(controller.dispose);
  await controller.start();
  return controller;
}

Future<void> _pump(WidgetTester tester, CloudSyncController? sync) {
  return tester.pumpWidget(
    ProviderScope(
      overrides: [cloudSyncProvider.overrideWithValue(sync)],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(body: SettingsSyncStatus()),
      ),
    ),
  );
}

void main() {
  testWidgets('without cloud sync the library is only on this phone', (
    tester,
  ) async {
    await _pump(tester, null);

    expect(find.text('Not backed up'), findsOneWidget);
    expect(find.text('Only on this phone'), findsOneWidget);
    expect(find.byKey(const Key('settings-sign-in')), findsNothing);
  });

  testWidgets('signed out offers to sign in', (tester) async {
    final sync = await tester.runAsync(() => _controller(signedIn: false));
    await _pump(tester, sync);
    await tester.pump();

    expect(find.text('Not backed up'), findsOneWidget);
    expect(find.byKey(const Key('settings-sign-in')), findsOneWidget);
    expect(find.byKey(const Key('settings-sync-now')), findsNothing);
  });

  testWidgets('signed in shows the account, sync and sign out', (tester) async {
    final sync = await tester.runAsync(() => _controller(signedIn: true));
    await _pump(tester, sync);
    await tester.pump();

    expect(find.text('Backed up'), findsOneWidget);
    expect(find.text('reader@example.com'), findsOneWidget);
    expect(find.byKey(const Key('settings-sync-now')), findsOneWidget);
    expect(find.byKey(const Key('settings-sign-out')), findsOneWidget);
    expect(find.byKey(const Key('settings-sign-in')), findsNothing);
  });
}
