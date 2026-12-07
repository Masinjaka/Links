import 'package:flutter/material.dart';

/// A piece of the details sheet's small print that does something when
/// tapped (edit the address, move the link to another collection): a
/// button named [label] for screen readers, with a quiet ripple.
class LinkDetailsTapLabel extends StatelessWidget {
  const LinkDetailsTapLabel({
    super.key,
    required this.label,
    required this.onTap,
    required this.child,
    this.padding = const EdgeInsets.symmetric(vertical: 2),
  });

  final String label;
  final VoidCallback onTap;
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
