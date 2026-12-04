import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/shared/presentation/widgets/spotlight_surface.dart';

/// Layout of the add sheets (and their full-page versions): scrolling
/// content over a [SpotlightSurface] washed with [wash], and the main
/// action pinned under it.
class SpotlightFormScaffold extends StatelessWidget {
  const SpotlightFormScaffold({
    super.key,
    required this.children,
    required this.bottomAction,
    this.sheetMode = false,
    this.wash,
    this.surfaceKey,
  });

  final List<Widget> children;
  final Widget bottomAction;
  final bool sheetMode;

  /// Colour of the picture being added; null shows the accent glow.
  final Color? wash;

  /// Key of the sheet's surface (sheet mode only).
  final Key? surfaceKey;

  static const padding = 24.0;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      children: [
        Expanded(
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(padding, 24, padding, 24),
            children: children,
          ),
        ),
        SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(padding, 12, padding, 18),
          child: bottomAction,
        ),
      ],
    );

    if (sheetMode) {
      return SpotlightSurface(
        key: surfaceKey,
        wash: wash,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: content,
      );
    }

    return Scaffold(
      backgroundColor: LinkVaultThemeTokens.background(context),
      body: SpotlightSurface(
        wash: wash,
        child: SafeArea(bottom: false, child: content),
      ),
    );
  }
}
