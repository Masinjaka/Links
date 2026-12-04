import 'package:flutter/material.dart';
import 'package:linkvault/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linkvault/features/settings/presentation/widgets/settings_list_row.dart';
import 'package:linkvault/features/settings/presentation/widgets/settings_section_card.dart';
import 'package:linkvault/features/cloud_sync/provider/cloud_sync_providers.dart';
import 'package:go_router/go_router.dart';

class CloudSyncSection extends ConsumerWidget {
  const CloudSyncSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(cloudSyncProvider);
    final text = AppLocalizations.of(context);
    if (controller == null) {
      return SettingsSectionCard(
        title: text.cloudSyncTitle,
        children: [
          Padding(
            padding: const EdgeInsets.all(22),
            child: Text(text.cloudSyncNotConfigured),
          ),
        ],
      );
    }
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final user = controller.user;
        return SettingsSectionCard(
          title: text.cloudSyncTitle,
          children: [
            if (user == null)
              SettingsListRow(
                icon: Icons.login,
                label: text.cloudSignIn,
                onTap: () => context.push('/login'),
              )
            else ...[
              Padding(
                padding: const EdgeInsets.all(22),
                child: Text(user.email),
              ),
              SettingsListRow(
                icon: Icons.sync,
                label: controller.busy ? text.cloudSyncing : text.cloudSyncNow,
                onTap: controller.busy ? null : controller.sync,
              ),
              SettingsListRow(
                icon: Icons.logout,
                label: text.cloudSignOut,
                onTap: controller.busy ? null : controller.signOut,
              ),
              Padding(
                padding: const EdgeInsets.all(22),
                child: Text(
                  controller.lastSynced == null
                      ? text.cloudOfflineAvailable
                      : text.cloudLastSynced(
                          TimeOfDay.fromDateTime(
                            controller.lastSynced!,
                          ).format(context),
                        ),
                ),
              ),
            ],
            if (controller.error != null)
              Padding(
                padding: const EdgeInsets.all(22),
                child: Text(
                  controller.error!,
                  semanticsLabel: controller.error,
                ),
              ),
          ],
        );
      },
    );
  }
}
