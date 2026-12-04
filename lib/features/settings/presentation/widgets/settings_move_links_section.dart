import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:linkvault/features/settings/presentation/widgets/csv_import_tile.dart';
import 'package:linkvault/features/settings/presentation/widgets/settings_move_tile.dart';
import 'package:linkvault/features/settings/provider/settings_providers.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/widgets/sheet_section_label.dart';

/// Bringing links in from a CSV file and saving them all out to one.
class SettingsMoveLinksSection extends ConsumerWidget {
  const SettingsMoveLinksSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = linkVaultLocalizationsOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetSectionLabel(text.moveLinks),
        Row(
          children: [
            const Expanded(child: CsvImportTile()),
            const SizedBox(width: 10),
            Expanded(
              child: SettingsMoveTile(
                key: const Key('settings-export-row'),
                icon: Icons.ios_share_rounded,
                label: text.exportLinksCsv,
                onTap: () => _export(context, ref),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final csv = await ref.read(settingsRepositoryProvider).exportLinksCsv();
    if (!context.mounted) return;
    await ref.read(csvFileSaverProvider).save(csv);
  }
}
