import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/core/database/app_database.dart';
import 'package:linkvault/features/cloud_sync/presentation/login_page.dart';
import 'package:linkvault/features/cloud_sync/provider/cloud_sync_providers.dart';
import 'package:linkvault/features/cloud_sync/repository/drift_sync_store.dart';
import 'package:linkvault/features/cloud_sync/service/cloud_sync_controller.dart';
import 'package:linkvault/features/cloud_sync/service/library_sync_engine.dart';
import 'package:linkvault/l10n/app_localizations.dart';
import 'fake_cloud_auth_repository.dart';
import 'memory_cloud_store.dart';

const settingsMarker = 'settings-page';

/// Pumps `/settings` with the login page pushed on top, like the real app.
Future<CloudSyncController> pumpLoginPage(WidgetTester tester) async {
  final db = AppDatabase(NativeDatabase.memory());
  final local = DriftSyncStore(db);
  final controller = CloudSyncController(
    FakeCloudAuthRepository()..signedOut = true,
    local,
    LibrarySyncEngine(local, MemoryCloudStore()),
    () {},
  );
  addTearDown(controller.dispose);
  addTearDown(db.close);
  final router = GoRouter(
    initialLocation: '/settings',
    routes: [
      GoRoute(
        path: '/settings',
        builder: (_, _) => const Scaffold(body: Text(settingsMarker)),
      ),
      GoRoute(path: '/login', builder: (_, _) => const LoginPage()),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [cloudSyncProvider.overrideWithValue(controller)],
      child: MaterialApp.router(
        theme: LinkVaultTheme.light(const Color(0xFFFF6262)),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        routerConfig: router,
      ),
    ),
  );
  router.push('/login');
  await tester.pumpAndSettle();
  return controller;
}
