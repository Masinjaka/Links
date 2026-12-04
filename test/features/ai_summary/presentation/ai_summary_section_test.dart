import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/core/database/app_database.dart';
import 'package:linkvault/features/ai_summary/domain/gemini_configuration.dart';
import 'package:linkvault/features/ai_summary/presentation/widgets/ai_summary_section.dart';
import 'package:linkvault/features/ai_summary/provider/ai_summary_providers.dart';
import 'package:linkvault/features/cloud_sync/provider/cloud_sync_providers.dart';
import 'package:linkvault/features/cloud_sync/repository/drift_sync_store.dart';
import 'package:linkvault/features/cloud_sync/service/cloud_sync_controller.dart';
import 'package:linkvault/features/cloud_sync/service/library_sync_engine.dart';
import 'package:linkvault/features/feed/repository/link_entities.dart';
import 'package:linkvault/l10n/app_localizations.dart';

import '../../../support/linkvault_test_harness.dart';
import '../../cloud_sync/support/fake_cloud_auth_repository.dart';
import '../../cloud_sync/support/memory_cloud_store.dart';

class _KeyedConfiguration extends GeminiConfiguration {
  const _KeyedConfiguration();
  @override
  String get apiKey => 'test-key';
}

const _description = 'Kinetic futurism reference.';

LinkWithTags _link({String? ai}) => LinkWithTags(
  link: primaryLink.link,
  preview: primaryLink.preview!.copyWith(aiSummary: Value(ai)),
  tags: const [],
);

Future<void> _pump(
  WidgetTester tester,
  LinkWithTags link, {
  required bool keyed,
  CloudSyncController? sync,
}) {
  return tester.pumpWidget(
    ProviderScope(
      overrides: [
        cloudSyncProvider.overrideWithValue(sync),
        if (keyed)
          geminiConfigurationProvider.overrideWithValue(
            const _KeyedConfiguration(),
          ),
      ],
      child: MaterialApp(
        theme: LinkVaultTheme.light(const Color(0xFFFF6262)),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: AiSummarySection(link: link, fallback: _description),
        ),
      ),
    ),
  );
}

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

void main() {
  testWidgets('without AI the page description is the summary', (tester) async {
    await _pump(tester, _link(), keyed: false);
    expect(find.text('Summary'), findsOneWidget);
    expect(find.text(_description), findsOneWidget);
    expect(find.text('AI TL;DR'), findsNothing);
    expect(find.byKey(const Key('ai-summary-generate')), findsNothing);
  });

  testWidgets('signed-out users see the description and a sign-in action', (
    tester,
  ) async {
    final sync = await tester.runAsync(() => _controller(signedIn: false));
    await _pump(tester, _link(), keyed: true, sync: sync);
    expect(find.text(_description), findsOneWidget);
    expect(find.byKey(const Key('ai-summary-sign-in')), findsOneWidget);
  });

  testWidgets('a stored TL;DR replaces the description', (tester) async {
    final sync = await tester.runAsync(() => _controller(signedIn: true));
    await _pump(tester, _link(ai: 'Short AI take.'), keyed: true, sync: sync);
    expect(find.text('AI TL;DR'), findsOneWidget);
    expect(find.text('Short AI take.'), findsOneWidget);
    expect(find.text(_description), findsNothing);
    expect(find.byKey(const Key('ai-summary-regenerate')), findsOneWidget);
  });

  testWidgets('signed in without a TL;DR offers to generate one', (
    tester,
  ) async {
    final sync = await tester.runAsync(() => _controller(signedIn: true));
    await _pump(tester, _link(), keyed: true, sync: sync);
    expect(find.text(_description), findsOneWidget);
    expect(find.byKey(const Key('ai-summary-generate')), findsOneWidget);
  });
}
