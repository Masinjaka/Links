import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/features/cloud_sync/provider/cloud_sync_providers.dart';
import 'package:linkvault/l10n/app_localizations.dart';
import 'package:linkvault/shared/presentation/widgets/library_circle_button.dart';
import 'package:linkvault/shared/presentation/widgets/compact_pill_button.dart';
import 'widgets/cloud_auth_form.dart';
import 'widgets/verification_form.dart';

class LoginPage extends ConsumerWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(cloudSyncProvider);
    final text = AppLocalizations.of(context);
    void close() => context.canPop() ? context.pop() : context.go('/settings');
    final theme = Theme.of(context);
    final border = OutlineInputBorder(
      borderRadius: LinkVaultThemeTokens.componentRadius,
      borderSide: BorderSide.none,
    );
    final accent = theme.colorScheme.primary;
    final accentInk = accent.computeLuminance() > .179
        ? Colors.black
        : Colors.white;
    return Theme(
      data: theme.copyWith(
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: LinkVaultThemeTokens.ink(context),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: LinkVaultThemeTokens.surface(context),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 18,
          ),
          border: border,
          enabledBorder: border,
          focusedBorder: border.copyWith(
            borderSide: BorderSide(color: LinkVaultThemeTokens.ink(context)),
          ),
        ),
      ),
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(28, 16, 28, 32),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      LibraryCircleButton(
                        icon: Icons.arrow_back_rounded,
                        tooltip: MaterialLocalizations.of(
                          context,
                        ).backButtonTooltip,
                        onPressed: close,
                      ),
                      Text(
                        'Rohy',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 48),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: LinkVaultThemeTokens.primary(context),
                        shape: BoxShape.circle,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Transform.rotate(
                          angle: -0.785398,
                          child: Icon(
                            Icons.link_rounded,
                            size: 48,
                            color: accentInk,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (controller == null)
                    Text(text.cloudSyncNotConfigured)
                  else
                    ListenableBuilder(
                      listenable: controller,
                      builder: (context, _) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (controller.pendingLogin != null)
                            VerificationForm(
                              controller: controller,
                              onSignedIn: close,
                            )
                          else if (controller.user == null)
                            CloudAuthForm(controller: controller)
                          else ...[
                            Text(
                              text.cloudConnected,
                              style: Theme.of(context).textTheme.displayMedium,
                            ),
                            const SizedBox(height: 12),
                            Text(controller.user!.email),
                            const SizedBox(height: 24),
                            CompactPillButton(
                              label: text.done,
                              height: 48,
                              expand: true,
                              onPressed: close,
                            ),
                          ],
                          if (controller.error != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: Semantics(
                                liveRegion: true,
                                child: Text(
                                  controller.error!,
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.error,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
