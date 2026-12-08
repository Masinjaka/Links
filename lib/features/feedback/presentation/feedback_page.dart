import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/features/cloud_sync/provider/cloud_sync_providers.dart';
import 'package:linkvault/features/feedback/domain/feedback_page_html.dart';
import 'package:linkvault/features/feedback/domain/feedback_user.dart';
import 'package:linkvault/features/feedback/domain/userjot_project.dart';
import 'package:linkvault/features/feedback/presentation/widgets/feedback_web_view_controller.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/widgets/library_circle_button.dart';

/// The UserJot feedback board on Android and iOS, signed in as the cloud
/// account when there is one. Closing the board leaves the page.
class FeedbackPage extends ConsumerStatefulWidget {
  const FeedbackPage({super.key});

  @override
  ConsumerState<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends ConsumerState<FeedbackPage> {
  WebViewController? _controller;

  void _close() => context.canPop() ? context.pop() : context.go('/settings');

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller != null) return;
    final background = LinkVaultThemeTokens.background(context);
    final account = ref.read(cloudSyncProvider);
    final signedIn = account?.verified == true ? account!.user : null;
    _controller =
        feedbackWebViewController(
          background: background,
          onClosed: () {
            if (mounted) _close();
          },
        )..loadHtmlString(
          feedbackPageHtml(
            user: signedIn == null
                ? null
                : FeedbackUser(
                    id: signedIn.$id,
                    email: signedIn.email,
                    name: signedIn.name,
                  ),
            dark: Theme.of(context).brightness == Brightness.dark,
            backgroundRgb: background.toARGB32() & 0xFFFFFF,
            languageCode: Localizations.localeOf(context).languageCode,
          ),
          baseUrl: userJotHostOrigin,
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('feedback-page'),
      backgroundColor: LinkVaultThemeTokens.background(context),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
              child: Row(
                children: [
                  LibraryCircleButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).backButtonTooltip,
                    onPressed: _close,
                  ),
                  const SizedBox(width: 16),
                  Text(
                    linkVaultLocalizationsOf(context).sendFeedback,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
            ),
            Expanded(child: WebViewWidget(controller: _controller!)),
          ],
        ),
      ),
    );
  }
}
