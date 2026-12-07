import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/features/settings/presentation/widgets/settings_version_footer.dart';
import 'package:linkvault/features/settings/provider/settings_providers.dart';
import 'package:linkvault/l10n/app_localizations.dart';

Future<void> _pump(WidgetTester tester, String version) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        installedAppVersionProvider.overrideWith((ref) async => version),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(body: SettingsVersionFooter()),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('shows the version without the build number', (tester) async {
    await _pump(tester, '1.0.2+2');

    expect(find.text('Rohy 1.0.2'), findsOneWidget);
  });

  testWidgets('shows nothing while the version is unknown', (tester) async {
    await _pump(tester, '');

    expect(find.byKey(const Key('settings-version')), findsNothing);
  });
}
