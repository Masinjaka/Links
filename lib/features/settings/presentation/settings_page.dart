import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/features/settings/presentation/widgets/erase_data_dialog.dart';
import 'package:linkvault/features/settings/presentation/widgets/settings_appearance_section.dart';
import 'package:linkvault/features/settings/presentation/widgets/settings_library_card.dart';
import 'package:linkvault/features/settings/presentation/widgets/settings_list_row.dart';
import 'package:linkvault/features/settings/presentation/widgets/settings_move_links_section.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';

/// Settings, library first: what is in the library and whether it is
/// backed up, then how the app looks, moving links, and erasing everything.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = linkVaultLocalizationsOf(context);
    return ColoredBox(
      color: LinkVaultThemeTokens.background(context),
      child: SafeArea(
        bottom: false,
        child: ListView(
          key: const Key('settings-page'),
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 132),
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Text(
                text.settingsPageTitle,
                style: Theme.of(
                  context,
                ).textTheme.displayLarge?.copyWith(letterSpacing: 1.2),
              ),
            ),
            const SizedBox(height: 22),
            const SettingsLibraryCard(),
            const SizedBox(height: 28),
            const SettingsAppearanceSection(),
            const SizedBox(height: 28),
            const SettingsMoveLinksSection(),
            const SizedBox(height: 28),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: ColoredBox(
                color: LinkVaultThemeTokens.ink(context).withValues(alpha: .06),
                child: SettingsListRow(
                  key: const Key('settings-erase-data-row'),
                  icon: Icons.delete_forever_outlined,
                  label: text.eraseData,
                  destructive: true,
                  onTap: () => showEraseDataDialog(context, ref),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
