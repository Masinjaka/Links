import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:linkvault/features/cloud_sync/provider/cloud_sync_providers.dart';
import 'package:linkvault/features/cloud_sync/service/cloud_sync_controller.dart';
import 'package:linkvault/features/feedback/provider/feedback_providers.dart';
import 'package:linkvault/features/settings/presentation/widgets/erase_data_dialog.dart';
import 'package:linkvault/features/settings/presentation/widgets/settings_group.dart';
import 'package:linkvault/features/settings/presentation/widgets/settings_list_row.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/widgets/app_toaster.dart';

/// The last group: Send feedback, Sign out while signed in, then Erase all data, the only
/// red row of Settings. Sign out spins only while it is signing out, not
/// while the library syncs.
class SettingsAccountGroup extends ConsumerStatefulWidget {
  const SettingsAccountGroup({super.key});

  @override
  ConsumerState<SettingsAccountGroup> createState() =>
      _SettingsAccountGroupState();
}

class _SettingsAccountGroupState extends ConsumerState<SettingsAccountGroup> {
  var _signingOut = false;

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(cloudSyncProvider);
    if (controller == null) return _group(context, null);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) =>
          _group(context, controller.user == null ? null : controller),
    );
  }

  Widget _group(BuildContext context, CloudSyncController? signedIn) {
    final text = linkVaultLocalizationsOf(context);
    return SettingsGroup(
      children: [
        SettingsListRow(
          key: const Key('settings-send-feedback'),
          icon: Icons.feedback_outlined,
          label: text.sendFeedback,
          chevron: true,
          onTap: _openFeedback,
        ),
        if (signedIn != null)
          SettingsListRow(
            key: const Key('settings-sign-out'),
            icon: Icons.logout_rounded,
            label: text.cloudSignOut,
            busy: _signingOut,
            onTap: _signingOut ? null : () => _signOut(signedIn),
          ),
        SettingsListRow(
          key: const Key('settings-erase-data-row'),
          icon: Icons.delete_outline_rounded,
          label: text.eraseAllData,
          destructive: true,
          onTap: () => showEraseDataDialog(context, ref),
        ),
      ],
    );
  }

  /// The web app has the widget on every page; native apps open its page.
  void _openFeedback() => kIsWeb
      ? ref.read(feedbackWidgetProvider).open()
      : context.push('/feedback');

  Future<void> _signOut(CloudSyncController controller) async {
    setState(() => _signingOut = true);
    await controller.signOut();
    if (!mounted) return;
    setState(() => _signingOut = false);
    final error = controller.error;
    if (controller.user != null && error != null) {
      showErrorToast(context, error);
    }
  }
}
