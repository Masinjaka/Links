import 'package:flutter/material.dart';

/// Even fill of the focused card's colour on the collapsed card right under
/// it.
class FocusCardReflection extends StatelessWidget {
  const FocusCardReflection({
    super.key,
    required this.color,
    required this.strength,
  });

  final Color color;
  final double strength;

  @override
  Widget build(BuildContext context) {
    final alpha = .18 * strength.clamp(0.0, 1.0);
    return IgnorePointer(
      child: ColoredBox(color: color.withValues(alpha: alpha)),
    );
  }
}
