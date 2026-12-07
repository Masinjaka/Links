import 'package:flutter/material.dart';

/// Keeps a multi-line text field from scrolling on its own, so a drag that
/// starts on it scrolls the page around it instead. Without this, a long
/// title (five lines and more) swallows vertical drags and only the rest
/// of the sheet seems to scroll. The caret still keeps itself in view
/// while editing: the field scrolls to it by code, not by drag.
class PageScrolledText extends StatelessWidget {
  const PageScrolledText({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(
        physics: const NeverScrollableScrollPhysics(),
        scrollbars: false,
        overscroll: false,
      ),
      child: child,
    );
  }
}
