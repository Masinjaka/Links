import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/features/settings/presentation/widgets/settings_appearance_group.dart';
import 'package:linkvault/features/settings/provider/settings_providers.dart';
import 'package:linkvault/l10n/app_localizations.dart';

void main() {
  testWidgets('settings appearance renders in the selected locale', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          selectedAppThemePreferenceProvider.overrideWithValue(
            AppThemePreference.light,
          ),
          selectedAccentToneProvider.overrideWithValue(AppAccentTone.red),
          selectedAppLanguageProvider.overrideWithValue(AppLanguage.french),
        ],
        child: MaterialApp(
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: SettingsAppearanceGroup()),
        ),
      ),
    );

    expect(find.text('APPARENCE'), findsOneWidget);
    expect(find.text('Thème'), findsOneWidget);
    expect(find.text('Accent'), findsOneWidget);
    expect(find.text('Langue'), findsOneWidget);
    expect(find.text('Français'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
