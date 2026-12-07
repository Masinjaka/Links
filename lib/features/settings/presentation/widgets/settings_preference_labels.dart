import 'package:linkvault/features/settings/provider/settings_providers.dart';
import 'package:linkvault/l10n/app_localizations.dart';

/// Display names of the theme, accent and language preferences.
String themeLabel(AppLocalizations text, AppThemePreference value) =>
    switch (value) {
      AppThemePreference.light => text.light,
      AppThemePreference.dark => text.dark,
      AppThemePreference.system => text.system,
    };

String accentLabel(AppLocalizations text, AppAccentTone value) =>
    switch (value) {
      AppAccentTone.red => text.red,
      AppAccentTone.green => text.green,
      AppAccentTone.blue => text.blue,
      AppAccentTone.purple => text.purple,
    };

String languageLabel(AppLocalizations text, AppLanguage value) =>
    switch (value) {
      AppLanguage.malagasy => text.malagasy,
      AppLanguage.french => text.french,
      AppLanguage.english => text.english,
    };
