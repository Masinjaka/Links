import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:linkvault/features/settings/domain/library_summary.dart';
import 'package:linkvault/features/settings/presentation/show_archived_library_sheet.dart';
import 'package:linkvault/features/settings/presentation/show_tags_library_sheet.dart';
import 'package:linkvault/features/settings/presentation/widgets/csv_import_tile.dart';
import 'package:linkvault/features/settings/presentation/widgets/settings_group.dart';
import 'package:linkvault/features/settings/presentation/widgets/settings_list_row.dart';
import 'package:linkvault/features/settings/provider/library_summary_provider.dart';
import 'package:linkvault/features/settings/provider/settings_providers.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';

/// What is in the library and moving it: tags and the archive (with their
/// counts), then CSV import and export. The label carries the link count.
class SettingsLibraryGroup extends ConsumerWidget {
  const SettingsLibraryGroup({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = linkVaultLocalizationsOf(context);
    final summary =
        ref.watch(librarySummaryProvider).value ?? const LibrarySummary();
    return SettingsGroup(
      key: const Key('settings-library-group'),
      label: '${text.library} · ${text.linkCount(summary.links)}',
      children: [
        SettingsListRow(
          key: const Key('settings-tags-row'),
          icon: Icons.sell_outlined,
          label: text.tags,
          value: '${summary.tags}',
          chevron: true,
          onTap: () => showTagsLibrarySheet(context),
        ),
        SettingsListRow(
          key: const Key('settings-archived-row'),
          icon: Icons.inventory_2_outlined,
          label: text.archived,
          value: '${summary.archived}',
          chevron: true,
          onTap: () => showArchivedLibrarySheet(context),
        ),
        const CsvImportTile(),
        SettingsListRow(
          key: const Key('settings-export-row'),
          icon: Icons.file_upload_outlined,
          label: text.exportToCsv,
          onTap: () => _export(ref),
        ),
      ],
    );
  }

  Future<void> _export(WidgetRef ref) async {
    final csv = await ref.read(settingsRepositoryProvider).exportLinksCsv();
    await ref.read(csvFileSaverProvider).save(csv);
  }
}
