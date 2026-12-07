import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linkvault/features/settings/provider/csv_import_providers.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/features/settings/presentation/widgets/settings_list_row.dart';
import 'package:linkvault/shared/presentation/widgets/app_toaster.dart';

/// The Import row: picks a CSV export, adds its links and says how many
/// came in (or why none did).
class CsvImportTile extends ConsumerStatefulWidget {
  const CsvImportTile({super.key});

  @override
  ConsumerState<CsvImportTile> createState() => _CsvImportTileState();
}

class _CsvImportTileState extends ConsumerState<CsvImportTile> {
  bool _busy = false;

  Future<void> _import() async {
    setState(() => _busy = true);
    try {
      final picker = ref.read(csvFilePickerProvider);
      final importer = ref.read(csvImporterProvider);
      final csv = await picker.pick();
      if (csv != null) {
        final result = await importer.import(csv);
        if (result.imported > 0) ref.read(csvImportPreviewTriggerProvider)();
        if (mounted) {
          showAppToast(
            context,
            linkVaultLocalizationsOf(
              context,
            ).csvImportSuccess(result.imported, result.skipped),
          );
        }
      }
    } on FormatException {
      if (mounted) {
        showAppToast(
          context,
          linkVaultLocalizationsOf(context).csvImportInvalid,
          tone: AppToastTone.error,
        );
      }
    } catch (error) {
      if (mounted) showErrorToast(context, error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => SettingsListRow(
    key: const Key('settings-import-row'),
    icon: Icons.file_download_outlined,
    label: linkVaultLocalizationsOf(context).importFromCsv,
    busy: _busy,
    onTap: _import,
  );
}
