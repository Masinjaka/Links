import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:linkvault/features/settings/presentation/widgets/settings_accent_dots.dart';
import 'package:linkvault/features/settings/presentation/widgets/settings_group.dart';
import 'package:linkvault/features/settings/presentation/widgets/settings_list_row.dart';
import 'package:linkvault/features/settings/presentation/widgets/settings_preference_labels.dart';
import 'package:linkvault/features/settings/presentation/widgets/settings_theme_swatch.dart';
import 'package:linkvault/features/settings/provider/settings_providers.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/widgets/choice_bottom_sheet.dart';

/// How the app looks and speaks. Theme and language show their current
/// value and open a choice sheet; the accent dots apply in place.
class SettingsAppearanceGroup extends ConsumerWidget {
  const SettingsAppearanceGroup({super.key});

  static const _themes = [
    AppThemePreference.system,
    AppThemePreference.light,
    AppThemePreference.dark,
  ];

  static const _languages = [
    AppLanguage.english,
    AppLanguage.french,
    AppLanguage.malagasy,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = linkVaultLocalizationsOf(context);
    final theme = ref.watch(selectedAppThemePreferenceProvider);
    final accent = ref.watch(selectedAccentToneProvider);
    final language = ref.watch(selectedAppLanguageProvider);
    return SettingsGroup(
      key: const Key('settings-appearance-group'),
      label: text.appearance,
      children: [
        SettingsListRow(
          key: const Key('settings-theme-row'),
          icon: Icons.contrast_rounded,
          label: text.theme,
          value: themeLabel(text, theme),
          chevron: true,
          onTap: () => _pickTheme(context, ref, theme),
        ),
        SettingsListRow(
          key: const Key('settings-accent-row'),
          icon: Icons.water_drop_outlined,
          label: text.accent,
          trailing: SettingsAccentDots(
            selected: accent,
            labelOf: (tone) => accentLabel(text, tone),
            onSelected: (tone) =>
                ref.read(selectedAccentToneProvider.notifier).select(tone),
          ),
        ),
        SettingsListRow(
          key: const Key('settings-language-row'),
          icon: Icons.language_rounded,
          label: text.language,
          value: languageLabel(text, language),
          chevron: true,
          onTap: () => _pickLanguage(context, ref, language),
        ),
      ],
    );
  }

  Future<void> _pickTheme(
    BuildContext context,
    WidgetRef ref,
    AppThemePreference current,
  ) async {
    final text = linkVaultLocalizationsOf(context);
    final picked = await showChoiceSheet<AppThemePreference>(
      context: context,
      title: text.theme,
      selected: current,
      options: [
        for (final value in _themes)
          ChoiceOption(
            key: ValueKey('settings-theme-${value.name}'),
            value: value,
            label: themeLabel(text, value),
            subtitle: value == AppThemePreference.system
                ? text.followsYourPhone
                : null,
            leading: SettingsThemeSwatch(theme: value),
          ),
      ],
    );
    if (picked != null) {
      ref.read(selectedAppThemePreferenceProvider.notifier).select(picked);
    }
  }

  Future<void> _pickLanguage(
    BuildContext context,
    WidgetRef ref,
    AppLanguage current,
  ) async {
    final text = linkVaultLocalizationsOf(context);
    final picked = await showChoiceSheet<AppLanguage>(
      context: context,
      title: text.language,
      selected: current,
      options: [
        for (final value in _languages)
          ChoiceOption(
            key: ValueKey('settings-language-${value.name}'),
            value: value,
            label: languageLabel(text, value),
          ),
      ],
    );
    if (picked != null) {
      ref.read(selectedAppLanguageProvider.notifier).select(picked);
    }
  }
}
