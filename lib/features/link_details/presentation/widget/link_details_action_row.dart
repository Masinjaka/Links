import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';

/// One row of the action list beside an upright video: an icon and its
/// label, 38 high. [accent] colours both (Open link), [active] puts just
/// the icon in the accent (a set favourite or pin) and [muted] greys both
/// (the rest of the options).
class LinkDetailsActionRow extends StatelessWidget {
  const LinkDetailsActionRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.accent = false,
    this.active = false,
    this.muted = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool accent;
  final bool active;
  final bool muted;

  static const height = 38.0;

  @override
  Widget build(BuildContext context) {
    final primary = LinkVaultThemeTokens.primary(context);
    final color = accent
        ? primary
        : muted
        ? LinkVaultThemeTokens.secondaryInk(context)
        : LinkVaultThemeTokens.ink(context);
    return Semantics(
      button: true,
      selected: active,
      child: InkWell(
        onTap: onPressed,
        child: SizedBox(
          height: height,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              spacing: 12,
              children: [
                Icon(icon, size: 18, color: active ? primary : color),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: color,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
