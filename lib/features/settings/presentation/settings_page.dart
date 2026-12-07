import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/features/settings/presentation/widgets/settings_account_group.dart';
import 'package:linkvault/features/settings/presentation/widgets/settings_appearance_group.dart';
import 'package:linkvault/features/settings/presentation/widgets/settings_backup_card.dart';
import 'package:linkvault/features/settings/presentation/widgets/settings_library_group.dart';
import 'package:linkvault/features/settings/presentation/widgets/settings_version_footer.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';

/// Settings as grouped rows: whether the library is backed up, then the
/// library (tags, archive, CSV), how the app looks, and signing out or
/// erasing everything, with the version at the foot.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: LinkVaultThemeTokens.background(context),
      child: SafeArea(
        bottom: false,
        child: ListView(
          key: const Key('settings-page'),
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 132),
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Text(
                linkVaultLocalizationsOf(context).settingsPageTitle,
                style: Theme.of(
                  context,
                ).textTheme.displayLarge?.copyWith(letterSpacing: 1),
              ),
            ),
            const SizedBox(height: 24),
            const SettingsBackupCard(),
            const SizedBox(height: 24),
            const SettingsLibraryGroup(),
            const SizedBox(height: 24),
            const SettingsAppearanceGroup(),
            const SizedBox(height: 24),
            const SettingsAccountGroup(),
            const SizedBox(height: 24),
            const SettingsVersionFooter(),
          ],
        ),
      ),
    );
  }
}
