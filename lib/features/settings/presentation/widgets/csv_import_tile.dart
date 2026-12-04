import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linkvault/features/settings/provider/csv_import_providers.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/features/settings/presentation/widgets/settings_move_tile.dart';

/// The Import tile: picks a CSV export, adds its links and says how many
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
    String? message;
    try {
      final picker = ref.read(csvFilePickerProvider);
      final importer = ref.read(csvImporterProvider);
      final csv = await picker.pick();
      if (csv != null) {
        final result = await importer.import(csv);
        if (!mounted) return;
        message = linkVaultLocalizationsOf(
          context,
        ).csvImportSuccess(result.imported, result.skipped);
      }
    } on FormatException {
      if (mounted) message = linkVaultLocalizationsOf(context).csvImportInvalid;
    } catch (_) {
      if (mounted) message = linkVaultLocalizationsOf(context).csvImportFailed;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (mounted && message != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) => SettingsMoveTile(
    key: const Key('settings-import-row'),
    icon: Icons.file_download_outlined,
    label: linkVaultLocalizationsOf(context).importLinksCsv,
    busy: _busy,
    onTap: _import,
  );
}
