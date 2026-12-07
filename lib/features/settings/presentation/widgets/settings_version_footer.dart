import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/features/settings/provider/settings_providers.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';

/// The installed version at the foot of Settings ("Rohy 1.0.2"); nothing
/// while it is unknown.
class SettingsVersionFooter extends ConsumerWidget {
  const SettingsVersionFooter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final version = ref.watch(installedAppVersionProvider).value;
    if (version == null || version.isEmpty) return const SizedBox.shrink();
    return Text(
      linkVaultLocalizationsOf(
        context,
      ).appVersionLabel(version.split('+').first),
      key: const Key('settings-version'),
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
        fontWeight: FontWeight.w400,
        color: LinkVaultThemeTokens.secondaryInk(context, alpha: .6),
      ),
    );
  }
}
