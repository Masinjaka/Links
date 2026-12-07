import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

import 'package:linkvault/core/video/video_source.dart';

/// Plays a YouTube, Vimeo, Facebook or TikTok video inline through the
/// provider's embed player. The iframe is hosted in a small page with an origin, because
/// providers refuse embeds that arrive without a referrer. [muted] starts
/// it silent (autoplay); the provider's own controls turn the sound on.
class EmbeddedVideoView extends StatefulWidget {
  const EmbeddedVideoView({
    super.key,
    required this.source,
    this.muted = false,
    this.placeholder,
  });

  final VideoSource source;
  final bool muted;

  /// Shown over the player until its page has loaded.
  final Widget? placeholder;

  @override
  State<EmbeddedVideoView> createState() => _EmbeddedVideoViewState();
}

class _EmbeddedVideoViewState extends State<EmbeddedVideoView> {
  late final WebViewController _controller = _create();
  var _loading = true;

  WebViewController _create() {
    final params = WebViewPlatform.instance is WebKitWebViewPlatform
        ? WebKitWebViewControllerCreationParams(
            allowsInlineMediaPlayback: true,
            mediaTypesRequiringUserAction: const {},
          )
        : const PlatformWebViewControllerCreationParams();
    final player = widget.source.playerUri.replace(
      queryParameters: {
        ...widget.source.playerUri.queryParameters,
        'autoplay': widget.source.kind == VideoSourceKind.facebook
            ? 'true'
            : '1',
        if (widget.muted)
          ...switch (widget.source.kind) {
            VideoSourceKind.vimeo ||
            VideoSourceKind.tiktok => const {'muted': '1', 'loop': '1'},
            _ => const {'mute': '1'},
          },
      },
    );
    final controller = WebViewController.fromPlatformCreationParams(params);
    final platform = controller.platform;
    if (platform is AndroidWebViewController) {
      // Android web views otherwise refuse to start media, muted or not,
      // until the page is touched: the video would never autoplay.
      platform.setMediaPlaybackRequiresUserGesture(false);
      AndroidWebViewController.enableDebugging(kDebugMode);
    }
    return controller
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            if (mounted) setState(() => _loading = false);
          },
          // Keep the sheet on the player: the host page loads, but links
          // that would replace it (provider logo, titles) do not.
          onNavigationRequest: (request) =>
              !request.isMainFrame ||
                  request.url.startsWith('about:') ||
                  request.url == 'https://${player.host}/'
              ? NavigationDecision.navigate
              : NavigationDecision.prevent,
        ),
      )
      ..loadHtmlString(
        _page(player.toString()),
        baseUrl: 'https://${player.host}',
      );
  }

  static String _page(String src) {
    final escaped = const HtmlEscape(HtmlEscapeMode.attribute).convert(src);
    return '<!doctype html><html><head>'
        '<meta name="viewport" content="width=device-width,initial-scale=1">'
        '<meta name="referrer" content="strict-origin-when-cross-origin">'
        '<style>html,body{margin:0;height:100%;background:#000}'
        'iframe{border:0;width:100%;height:100%}</style></head><body>'
        '<iframe src="$escaped" allow="autoplay; encrypted-media; '
        'picture-in-picture; fullscreen" allowfullscreen></iframe>'
        '</body></html>';
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        WebViewWidget(controller: _controller),
        if (_loading)
          widget.placeholder ??
              const Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              ),
      ],
    );
  }
}
