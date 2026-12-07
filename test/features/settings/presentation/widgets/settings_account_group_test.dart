import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/features/settings/presentation/widgets/settings_account_group.dart';

import '../../support/settings_cloud_sync_fixture.dart';

void main() {
  testWidgets('signed out, only Erase all data is offered', (tester) async {
    final sync = await tester.runAsync(
      () => settingsSyncController(signedIn: false),
    );
    await pumpSettingsSection(tester, const SettingsAccountGroup(), sync: sync);
    await tester.pump();

    expect(find.byKey(const Key('settings-sign-out')), findsNothing);
    expect(find.byKey(const Key('settings-erase-data-row')), findsOneWidget);
  });

  testWidgets('signed in, Sign out sits above Erase all data', (tester) async {
    final sync = await tester.runAsync(
      () => settingsSyncController(signedIn: true),
    );
    await pumpSettingsSection(tester, const SettingsAccountGroup(), sync: sync);
    await tester.pump();

    final signOut = find.byKey(const Key('settings-sign-out'));
    final erase = find.byKey(const Key('settings-erase-data-row'));
    expect(signOut, findsOneWidget);
    expect(
      tester.getTopLeft(signOut).dy,
      lessThan(tester.getTopLeft(erase).dy),
    );
  });

  testWidgets('Sign out does not spin while the library syncs', (tester) async {
    final sync = await tester.runAsync(
      () => settingsSyncController(signedIn: true),
    );
    await pumpSettingsSection(tester, const SettingsAccountGroup(), sync: sync);
    await tester.pump();

    sync!
      ..busy = true
      ..notifyListeners();
    await tester.pump();

    expect(
      find.descendant(
        of: find.byKey(const Key('settings-sign-out')),
        matching: find.byType(CircularProgressIndicator),
      ),
      findsNothing,
    );
    sync
      ..busy = false
      ..notifyListeners();
  });
}
