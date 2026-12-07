import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/shared/presentation/widgets/frosted_pill.dart';

/// One action in the row under the title: a 36-high frosted pill with an
/// icon and a short label, filled with the accent when [primary] (Open
/// link). [active] puts the icon in the accent (a set pin). Without a
/// [label] it is round and [tooltip] names it.
class LinkDetailsActionChip extends StatelessWidget {
  const LinkDetailsActionChip({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.label,
    this.primary = false,
    this.active = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final String? label;
  final bool primary;
  final bool active;

  static const height = 36.0;

  @override
  Widget build(BuildContext context) {
    final accent = LinkVaultThemeTokens.primary(context);
    final foreground = primary
        ? LinkVaultThemeTokens.onPrimary(context)
        : LinkVaultThemeTokens.ink(context);
    final glyph = Icon(icon, size: 18, color: active ? accent : foreground);
    final label = this.label;
    return Semantics(
      button: true,
      selected: active,
      child: FrostedPill(
        height: height,
        width: label == null ? height : null,
        strength: 1.25,
        color: primary ? accent : null,
        padding: EdgeInsets.fromLTRB(12, 0, primary ? 16 : 14, 0),
        tooltip: label == null ? tooltip : null,
        onTap: onPressed,
        child: label == null
            ? Center(child: glyph)
            : Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  glyph,
                  Text(
                    label,
                    maxLines: 1,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: foreground,
                      fontSize: primary ? 14 : 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
