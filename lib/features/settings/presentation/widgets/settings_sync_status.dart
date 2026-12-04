import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/features/cloud_sync/provider/cloud_sync_providers.dart';
import 'package:linkvault/features/cloud_sync/service/cloud_sync_controller.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/widgets/compact_pill_button.dart';

/// Whether the library is backed up: an orange dot while it lives only on
/// this phone (with Sign in), a green one once signed in (with Sync now,
/// the last sync and Sign out).
class SettingsSyncStatus extends ConsumerWidget {
  const SettingsSyncStatus({super.key});

  static const _offline = Color(0xFFFF9F0A);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(cloudSyncProvider);
    if (controller == null) return _row(context, null);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => _row(context, controller),
    );
  }

  Widget _row(BuildContext context, CloudSyncController? controller) {
    final text = linkVaultLocalizationsOf(context);
    final textTheme = Theme.of(context).textTheme;
    final secondary = LinkVaultThemeTokens.secondaryInk(context);
    final user = controller?.user;
    final busy = controller?.busy ?? false;
    final error = controller?.error;
    final small = textTheme.bodySmall?.copyWith(fontSize: 12, color: secondary);
    return Column(
      key: const Key('settings-sync-status'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: user == null ? _offline : LinkVaultColors.success,
                shape: BoxShape.circle,
              ),
              child: const SizedBox.square(dimension: 10),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user == null ? text.notBackedUp : text.backedUp,
                    style: textTheme.titleSmall?.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    user?.email ?? text.onlyOnThisPhone,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: small?.copyWith(fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            if (controller != null && user == null)
              CompactPillButton(
                key: const Key('settings-sign-in'),
                label: text.cloudSignIn,
                tone: CompactPillTone.ink,
                height: 36,
                busy: busy,
                onPressed: () => context.push('/login'),
              )
            else if (controller != null)
              CompactPillButton(
                key: const Key('settings-sync-now'),
                label: busy ? text.cloudSyncing : text.cloudSyncNow,
                icon: Icons.sync_rounded,
                tone: CompactPillTone.surface,
                height: 36,
                busy: busy,
                onPressed: controller.sync,
              ),
          ],
        ),
        if (controller != null && user != null)
          Padding(
            padding: const EdgeInsets.only(left: 22, top: 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    controller.lastSynced == null
                        ? text.cloudOfflineAvailable
                        : text.cloudLastSynced(
                            TimeOfDay.fromDateTime(
                              controller.lastSynced!,
                            ).format(context),
                          ),
                    style: small,
                  ),
                ),
                TextButton(
                  key: const Key('settings-sign-out'),
                  onPressed: busy ? null : controller.signOut,
                  style: TextButton.styleFrom(
                    foregroundColor: secondary,
                    visualDensity: VisualDensity.compact,
                    textStyle: small?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  child: Text(text.cloudSignOut),
                ),
              ],
            ),
          ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(left: 22, top: 6),
            child: Text(
              error,
              style: small?.copyWith(color: LinkVaultColors.destructive),
            ),
          ),
      ],
    );
  }
}
