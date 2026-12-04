import 'package:flutter/material.dart';

/// Compact circular icon button that sits on top of images or video
/// (options, pin, favourite), with a translucent dark backing so it reads on
/// any picture.
class OverlayCircleButton extends StatelessWidget {
  const OverlayCircleButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.size = 36,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.black.withValues(alpha: .55),
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox.square(
            dimension: size,
            child: Icon(icon, size: size * .5, color: Colors.white),
          ),
        ),
      ),
    );
  }
}
