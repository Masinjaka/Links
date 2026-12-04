import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';

/// The short bar at the top of a bottom sheet that shows it can be dragged
/// down to close.
class SheetGrabHandle extends StatelessWidget {
  const SheetGrabHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('sheet-grab-handle'),
      width: 36,
      height: 6,
      decoration: BoxDecoration(
        color: LinkVaultThemeTokens.surface(context),
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}
