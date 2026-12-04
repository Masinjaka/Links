import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linkvault/core/database/app_database.dart';
import 'package:linkvault/features/add_link/domain/normalized_url.dart';
import 'package:linkvault/features/cloud_sync/repository/drift_sync_store.dart';
import 'package:linkvault/features/cloud_sync/service/library_sync_engine.dart';
import '../support/memory_cloud_store.dart';

void main() {
  test('browser bookmark is imported into the mobile library', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final payload = File(
      'clients/fixtures/browser-bookmark.json',
    ).readAsStringSync().trim();
    final data = jsonDecode(payload) as Map<String, dynamic>;
    final url = data['url'] as String;
    final cloud = MemoryCloudStore()..records['link:$url'] = payload;
    final sync = LibrarySyncEngine(DriftSyncStore(database), cloud);

    await sync.sync('owner');
    final imported = await database.select(database.links).getSingle();
    expect(imported.title, 'Browser reading list');
    expect(imported.url, url);
    expect(
      imported.normalizedUrl,
      const UrlNormalizer().normalize(url).normalized,
    );
    expect(imported.urlHash, const UrlNormalizer().normalize(url).hash);
    await sync.sync('owner');
    expect(cloud.writes, 0);
  });
}
