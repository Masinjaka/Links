import 'dart:async';
import 'package:appwrite/appwrite.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linkvault/core/database/providers/database_providers.dart';
import 'package:linkvault/features/settings/provider/settings_providers.dart';
import 'package:linkvault/features/cloud_sync/domain/appwrite_configuration.dart';
import 'package:linkvault/features/cloud_sync/repository/appwrite_auth_repository.dart';
import 'package:linkvault/features/cloud_sync/repository/appwrite_record_store.dart';
import 'package:linkvault/features/cloud_sync/repository/drift_sync_store.dart';
import 'package:linkvault/features/cloud_sync/service/cloud_sync_controller.dart';
import 'package:linkvault/features/cloud_sync/service/library_sync_engine.dart';

final cloudSyncProvider = Provider<CloudSyncController?>((ref) {
  const configuration = AppwriteConfiguration();
  if (!configuration.isConfigured) return null;
  final client = Client()
      .setEndpoint(configuration.endpoint)
      .setProject(configuration.projectId);
  final local = DriftSyncStore(ref.watch(appDatabaseProvider));
  final controller = CloudSyncController(
    AppwriteAuthRepository(Account(client)),
    local,
    LibrarySyncEngine(
      local,
      AppwriteRecordStore(TablesDB(client), configuration),
    ),
    () {
      ref.invalidate(selectedAppThemePreferenceProvider);
      ref.invalidate(selectedAccentToneProvider);
      ref.invalidate(selectedAppLanguageProvider);
    },
  );
  ref.onDispose(controller.dispose);
  unawaited(
    ref.read(seedDatabaseProvider.future).then((_) => controller.start()),
  );
  return controller;
});
