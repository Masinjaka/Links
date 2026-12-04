import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:linkvault/features/settings/presentation/widgets/settings_accent_dots.dart';
import 'package:linkvault/features/settings/presentation/widgets/settings_language_segment.dart';
import 'package:linkvault/features/settings/presentation/widgets/settings_theme_tile.dart';
import 'package:linkvault/features/settings/provider/settings_providers.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/widgets/sheet_section_label.dart';

/// How the app looks and speaks, chosen in place: theme drawings, accent
/// dots and the language track. Each choice applies at once.
class SettingsAppearanceSection extends ConsumerWidget {
  const SettingsAppearanceSection({super.key});

  static const _themes = [
    AppThemePreference.system,
    AppThemePreference.light,
    AppThemePreference.dark,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = linkVaultLocalizationsOf(context);
    final theme = ref.watch(selectedAppThemePreferenceProvider);
    final accent = ref.watch(selectedAccentToneProvider);
    final language = ref.watch(selectedAppLanguageProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetSectionLabel(text.theme),
        Row(
          children: [
            for (final (index, value) in _themes.indexed) ...[
              if (index > 0) const SizedBox(width: 10),
              Expanded(
                child: SettingsThemeTile(
                  key: ValueKey('settings-theme-${value.name}'),
                  theme: value,
                  label: _themeLabel(text, value),
                  selected: value == theme,
                  onTap: () => ref
                      .read(selectedAppThemePreferenceProvider.notifier)
                      .select(value),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(child: SheetSectionLabel(text.accentColor)),
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SettingsAccentDots(
                selected: accent,
                labelOf: (tone) => _accentLabel(text, tone),
                onSelected: (tone) =>
                    ref.read(selectedAccentToneProvider.notifier).select(tone),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SheetSectionLabel(text.language),
        SettingsLanguageSegment(
          selected: language,
          labelOf: (value) => _languageLabel(text, value),
          onSelected: (value) =>
              ref.read(selectedAppLanguageProvider.notifier).select(value),
        ),
      ],
    );
  }

  String _themeLabel(AppLocalizations text, AppThemePreference value) =>
      switch (value) {
        AppThemePreference.light => text.light,
        AppThemePreference.dark => text.dark,
        AppThemePreference.system => text.system,
      };

  String _accentLabel(AppLocalizations text, AppAccentTone value) =>
      switch (value) {
        AppAccentTone.red => text.red,
        AppAccentTone.green => text.green,
        AppAccentTone.blue => text.blue,
        AppAccentTone.purple => text.purple,
      };

  String _languageLabel(AppLocalizations text, AppLanguage value) =>
      switch (value) {
        AppLanguage.malagasy => text.malagasy,
        AppLanguage.french => text.french,
        AppLanguage.english => text.english,
      };
}
