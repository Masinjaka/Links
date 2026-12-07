import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/core/database/app_database.dart';
import 'package:linkvault/features/cloud_sync/provider/cloud_sync_providers.dart';
import 'package:linkvault/features/cloud_sync/repository/drift_sync_store.dart';
import 'package:linkvault/features/cloud_sync/service/cloud_sync_controller.dart';
import 'package:linkvault/features/cloud_sync/service/library_sync_engine.dart';
import 'package:linkvault/features/settings/domain/library_summary.dart';
import 'package:linkvault/features/settings/provider/library_summary_provider.dart';
import 'package:linkvault/l10n/app_localizations.dart';

import '../../cloud_sync/support/fake_cloud_auth_repository.dart';
import '../../cloud_sync/support/memory_cloud_store.dart';

/// A started sync controller over an in-memory library, signed in as
/// reader@example.com or signed out.
Future<CloudSyncController> settingsSyncController({
  required bool signedIn,
}) async {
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

/// Pumps [child] with [sync] as the cloud controller and a library of
/// [links] links.
Future<void> pumpSettingsSection(
  WidgetTester tester,
  Widget child, {
  CloudSyncController? sync,
  int links = 7,
}) {
  return tester.pumpWidget(
    ProviderScope(
      overrides: [
        cloudSyncProvider.overrideWithValue(sync),
        librarySummaryProvider.overrideWith(
          (ref) => Stream.value(LibrarySummary(links: links)),
        ),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(body: child),
      ),
    ),
  );
}
