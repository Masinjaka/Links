import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/features/cloud_sync/provider/cloud_sync_providers.dart';
import 'package:linkvault/features/cloud_sync/service/cloud_sync_controller.dart';
import 'package:linkvault/features/settings/domain/library_summary.dart';
import 'package:linkvault/features/settings/provider/library_summary_provider.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/errors/app_error_message.dart';
import 'package:linkvault/shared/presentation/widgets/app_toaster.dart';
import 'package:linkvault/shared/presentation/widgets/compact_pill_button.dart';

/// The top of Settings: whether the library is backed up. Signed out, an
/// accent-tinted card asks to sign in; signed in, a quiet card shows the
/// account, the last sync and Sync now.
class SettingsBackupCard extends ConsumerWidget {
  const SettingsBackupCard({super.key});

  static const _offline = Color(0xFFFF9F0A);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final links =
        (ref.watch(librarySummaryProvider).value ?? const LibrarySummary())
            .links;
    final controller = ref.watch(cloudSyncProvider);
    if (controller == null) return _card(context, null, links);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => _card(context, controller, links),
    );
  }

  Widget _card(BuildContext context, CloudSyncController? sync, int links) {
    final text = linkVaultLocalizationsOf(context);
    final textTheme = Theme.of(context).textTheme;
    final secondary = LinkVaultThemeTokens.secondaryInk(context);
    final user = sync?.user;
    final busy = sync?.busy ?? false;
    final error = sync?.error;
    final email = user?.email ?? '';
    final synced = sync?.lastSynced;
    final title = user != null
        ? text.backedUp
        : sync == null
        ? text.notBackedUp
        : text.settingsBackUpTitle;
    final subtitle = user != null
        ? (synced == null
              ? email
              : text.cloudSyncedAt(
                  TimeOfDay.fromDateTime(synced).format(context),
                ))
        : sync == null
        ? text.onlyOnThisPhone
        : text.settingsLinksOnlyHere(links);
    return DecoratedBox(
      key: const Key('settings-backup-card'),
      decoration: BoxDecoration(
        color: user == null
            ? LinkVaultThemeTokens.primary(context).withValues(alpha: .1)
            : LinkVaultThemeTokens.ink(context).withValues(alpha: .045),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _avatar(context, user == null ? null : email),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (user != null) ...[
                            const DecoratedBox(
                              decoration: BoxDecoration(
                                color: LinkVaultColors.success,
                                shape: BoxShape.circle,
                              ),
                              child: SizedBox.square(dimension: 8),
                            ),
                            const SizedBox(width: 6),
                          ],
                          Flexible(
                            child: Text(
                              title,
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(color: secondary),
                      ),
                    ],
                  ),
                ),
                if (sync != null) ...[
                  const SizedBox(width: 10),
                  user == null
                      ? CompactPillButton(
                          key: const Key('settings-sign-in'),
                          label: text.cloudSignIn,
                          tone: CompactPillTone.ink,
                          height: 36,
                          busy: busy,
                          onPressed: () => context.push('/login'),
                        )
                      : CompactPillButton(
                          key: const Key('settings-sync-now'),
                          label: busy ? text.cloudSyncing : text.cloudSyncNow,
                          tone: CompactPillTone.plain,
                          height: 36,
                          busy: busy,
                          onPressed: () => _syncNow(context, sync),
                        ),
                ],
              ],
            ),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(left: 58, top: 8),
                child: Text(
                  errorMessageOf(context, error),
                  style: textTheme.bodySmall?.copyWith(
                    color: LinkVaultColors.destructive,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Syncs at the tap, and says so in a toast if it fails.
  Future<void> _syncNow(BuildContext context, CloudSyncController sync) async {
    await sync.sync();
    final error = sync.error;
    if (error != null && context.mounted) showErrorToast(context, error);
  }

  /// The account's initial on the accent, or a cloud-off mark when the
  /// library isn't backed up.
  Widget _avatar(BuildContext context, String? email) {
    final initial = email == null || email.isEmpty
        ? null
        : email.characters.first.toUpperCase();
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: initial == null
            ? LinkVaultThemeTokens.background(context)
            : LinkVaultThemeTokens.primary(context),
      ),
      child: initial == null
          ? const Icon(Icons.cloud_off_rounded, size: 22, color: _offline)
          : Text(
              initial,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: LinkVaultThemeTokens.onPrimary(context),
              ),
            ),
    );
  }
}
