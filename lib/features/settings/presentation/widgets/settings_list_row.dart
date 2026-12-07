import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';

/// One row of a settings group: an icon, a label, then the current value
/// and a chevron when it opens something. [trailing] replaces the value
/// (accent dots); [busy] swaps the icon for a spinner and ignores taps.
class SettingsListRow extends StatelessWidget {
  const SettingsListRow({
    super.key,
    required this.icon,
    required this.label,
    this.value,
    this.trailing,
    this.onTap,
    this.chevron = false,
    this.destructive = false,
    this.busy = false,
  });

  final IconData icon;
  final String label;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool chevron;
  final bool destructive;
  final bool busy;

  static const height = 56.0;

  /// Where the label starts: dividers between rows are inset to it.
  static const labelInset = 16.0 + 22 + 14;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final secondary = LinkVaultThemeTokens.secondaryInk(context);
    final color = destructive
        ? LinkVaultColors.destructive
        : LinkVaultThemeTokens.ink(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: busy ? null : onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: height),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                SizedBox.square(
                  dimension: 22,
                  child: busy
                      ? Padding(
                          padding: const EdgeInsets.all(3),
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: color,
                          ),
                        )
                      : Icon(icon, size: 22, color: color),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    style: textTheme.bodyLarge?.copyWith(
                      color: color,
                      fontWeight: destructive
                          ? FontWeight.w700
                          : FontWeight.w600,
                    ),
                  ),
                ),
                if (trailing != null)
                  trailing!
                else if (value != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 12),
                    child: Text(
                      value!,
                      style: textTheme.bodyLarge?.copyWith(
                        fontSize: 15,
                        color: secondary,
                      ),
                    ),
                  ),
                if (chevron)
                  Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: Icon(
                      Icons.chevron_right_rounded,
                      size: 22,
                      color: LinkVaultThemeTokens.secondaryInk(
                        context,
                        alpha: .5,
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
