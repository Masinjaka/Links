import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

import 'package:linkvault/features/feedback/domain/userjot_project.dart';
import 'package:linkvault/features/feedback/service/feedback_image_picker.dart';

/// A web view controller for the in-app feedback page. Android web views
/// ignore `<input type="file">` unless the app answers it: the answer is the
/// system picker, so screenshots can be attached. iOS handles it natively.
WebViewController feedbackWebViewController({
  required Color background,
  required VoidCallback onClosed,
  FeedbackImagePicker picker = const FeedbackImagePicker(),
}) {
  final controller = WebViewController();
  final platform = controller.platform;
  if (platform is AndroidWebViewController) {
    AndroidWebViewController.enableDebugging(kDebugMode);
    platform.setOnShowFileSelector(
      (params) => picker.pick(
        acceptTypes: params.acceptTypes,
        multiple: params.mode == FileSelectorMode.openMultiple,
      ),
    );
  }
  return controller
    ..setJavaScriptMode(JavaScriptMode.unrestricted)
    ..setBackgroundColor(background)
    ..addJavaScriptChannel(
      userJotAppChannel,
      onMessageReceived: (message) {
        if (message.message == 'close') onClosed();
      },
    )
    ..setNavigationDelegate(
      NavigationDelegate(
        // Keep the board in the app; links out of it open in the browser.
        onNavigationRequest: (request) {
          if (!request.isMainFrame ||
              request.url.startsWith(userJotHostOrigin) ||
              request.url.startsWith('about:')) {
            return NavigationDecision.navigate;
          }
          final uri = Uri.tryParse(request.url);
          if (uri != null) {
            launchUrl(uri, mode: LaunchMode.externalApplication);
          }
          return NavigationDecision.prevent;
        },
      ),
    );
}
