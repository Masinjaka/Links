import 'package:flutter/material.dart';

import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/widgets/overlay_circle_button.dart';

/// The button in an upright video's top corner that switches it between
/// beside the title ([large] false: offers the larger view) and large above
/// it ([large] true: offers to make it smaller again).
class LinkDetailsVideoSizeButton extends StatelessWidget {
  const LinkDetailsVideoSizeButton({
    super.key,
    required this.large,
    required this.onPressed,
  });

  final bool large;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final text = linkVaultLocalizationsOf(context);
    return OverlayCircleButton(
      key: const Key('link-details-video-size'),
      icon: large ? Icons.close_fullscreen_rounded : Icons.open_in_full_rounded,
      tooltip: large ? text.smallerVideo : text.largerVideo,
      size: 32,
      onPressed: onPressed,
    );
  }
}
