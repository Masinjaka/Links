import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/features/settings/domain/library_summary.dart';
import 'package:linkvault/features/settings/presentation/show_archived_library_sheet.dart';
import 'package:linkvault/features/settings/presentation/show_tags_library_sheet.dart';
import 'package:linkvault/features/settings/presentation/widgets/settings_count_chip.dart';
import 'package:linkvault/features/settings/presentation/widgets/settings_sync_status.dart';
import 'package:linkvault/features/settings/provider/library_summary_provider.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';

/// The top of Settings: how big the library is, its tags and archive, and
/// whether it is backed up.
class SettingsLibraryCard extends ConsumerWidget {
  const SettingsLibraryCard({super.key});

  static const _radius = 24.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = linkVaultLocalizationsOf(context);
    final textTheme = Theme.of(context).textTheme;
    final ink = LinkVaultThemeTokens.ink(context);
    final summary =
        ref.watch(librarySummaryProvider).value ?? const LibrarySummary();
    return DecoratedBox(
      key: const Key('settings-library-card'),
      decoration: BoxDecoration(
        color: ink.withValues(alpha: .06),
        borderRadius: BorderRadius.circular(_radius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              text.yourLibrary.toUpperCase(),
              style: textTheme.labelMedium?.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: .8,
                color: LinkVaultThemeTokens.secondaryInk(context),
              ),
            ),
            const SizedBox(height: 8),
            Text.rich(
              key: const Key('settings-library-counts'),
              TextSpan(
                children: [
                  TextSpan(
                    text: text.linkCount(summary.links),
                    style: textTheme.displayMedium?.copyWith(
                      fontSize: 34,
                      height: 1.1,
                    ),
                  ),
                  TextSpan(
                    text: '  ${text.inCollections(summary.collections)}',
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 14,
                      color: LinkVaultThemeTokens.secondaryInk(context),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                SettingsCountChip(
                  key: const Key('settings-tags-row'),
                  label: text.tags,
                  count: summary.tags,
                  onTap: () => showTagsLibrarySheet(context),
                ),
                SettingsCountChip(
                  key: const Key('settings-archived-row'),
                  label: text.archived,
                  count: summary.archived,
                  onTap: () => showArchivedLibrarySheet(context),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Divider(
                height: 1,
                thickness: .6,
                color: ink.withValues(alpha: .12),
              ),
            ),
            const SettingsSyncStatus(),
          ],
        ),
      ),
    );
  }
}
