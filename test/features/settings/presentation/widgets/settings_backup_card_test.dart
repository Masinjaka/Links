import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/features/settings/presentation/widgets/settings_backup_card.dart';

import '../../support/settings_cloud_sync_fixture.dart';

void main() {
  testWidgets('without cloud sync the library is only on this phone', (
    tester,
  ) async {
    await pumpSettingsSection(tester, const SettingsBackupCard());

    expect(find.text('Not backed up'), findsOneWidget);
    expect(find.text('Only on this phone'), findsOneWidget);
    expect(find.byKey(const Key('settings-sign-in')), findsNothing);
    expect(find.byIcon(Icons.cloud_off_rounded), findsOneWidget);
  });

  testWidgets('signed out counts the links at risk and offers sign in', (
    tester,
  ) async {
    final sync = await tester.runAsync(
      () => settingsSyncController(signedIn: false),
    );
    await pumpSettingsSection(tester, const SettingsBackupCard(), sync: sync);
    await tester.pump();

    expect(find.text('Back up your library'), findsOneWidget);
    expect(find.text('7 links are only on this phone'), findsOneWidget);
    expect(find.byKey(const Key('settings-sign-in')), findsOneWidget);
    expect(find.byKey(const Key('settings-sync-now')), findsNothing);
  });

  testWidgets('signed in shows the account and Sync now', (tester) async {
    final sync = await tester.runAsync(
      () => settingsSyncController(signedIn: true),
    );
    await pumpSettingsSection(tester, const SettingsBackupCard(), sync: sync);
    await tester.pump();

    expect(find.text('Backed up'), findsOneWidget);
    expect(find.text('R'), findsOneWidget);
    expect(find.byKey(const Key('settings-sync-now')), findsOneWidget);
    expect(find.byKey(const Key('settings-sign-in')), findsNothing);
  });
}
