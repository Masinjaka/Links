import 'package:linkvault/shared/presentation/widgets/keyboard_aware_sheet.dart';
import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/shared/presentation/widgets/sheet_grab_handle.dart';

Future<T?> showLibraryBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  required Key surfaceKey,
  double? height,
  double? heightFactor,
  double handleSpacing = 22,
}) {
  assert(height == null || heightFactor == null);
  return showKeyboardAwareSheet<T>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: .36),
    showHandle: false, // The surface lays out its own handle.
    builder: (context) {
      Widget sheet = LibraryBottomSheetSurface(
        key: surfaceKey,
        handleSpacing: handleSpacing,
        child: builder(context),
      );
      if (height != null) sheet = SizedBox(height: height, child: sheet);
      if (heightFactor != null) {
        sheet = FractionallySizedBox(heightFactor: heightFactor, child: sheet);
      }
      return sheet;
    },
  );
}

class LibraryBottomSheetSurface extends StatelessWidget {
  const LibraryBottomSheetSurface({
    super.key,
    required this.child,
    this.handleSpacing = 22,
  });

  final Widget child;
  final double handleSpacing;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: LinkVaultThemeTokens.background(context),
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        side: BorderSide(
          color: LinkVaultThemeTokens.secondaryInk(context, alpha: .18),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 9),
          const SheetGrabHandle(),
          SizedBox(height: handleSpacing),
          Flexible(child: child),
        ],
      ),
    );
  }
}
