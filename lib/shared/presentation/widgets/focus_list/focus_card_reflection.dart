import 'package:flutter/material.dart';

/// Glow of the focused neighbour's colour on a collapsed card, strongest on
/// the edge that faces the focused card.
class FocusCardReflection extends StatelessWidget {
  const FocusCardReflection({
    super.key,
    required this.color,
    required this.strength,
    required this.fromBelow,
  });

  final Color color;
  final double strength;
  final bool fromBelow;

  @override
  Widget build(BuildContext context) {
    final alpha = .34 * strength.clamp(0.0, 1.0);
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: fromBelow ? Alignment.bottomCenter : Alignment.topCenter,
            end: fromBelow ? Alignment.topCenter : Alignment.bottomCenter,
            colors: [
              color.withValues(alpha: alpha),
              color.withValues(alpha: alpha * .25),
            ],
          ),
        ),
      ),
    );
  }
}
