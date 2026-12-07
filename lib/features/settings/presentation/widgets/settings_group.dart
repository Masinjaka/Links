import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/features/settings/presentation/widgets/settings_list_row.dart';

/// A rounded group of settings rows, split by dividers inset to the
/// labels, under an optional small uppercase [label].
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({super.key, this.label, required this.children});

  final String? label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final ink = LinkVaultThemeTokens.ink(context);
    final title = label;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              title.toUpperCase(),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: LinkVaultThemeTokens.secondaryInk(context),
                fontWeight: FontWeight.w800,
                letterSpacing: .8,
              ),
            ),
          ),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: ColoredBox(
            color: ink.withValues(alpha: .045),
            child: Column(
              children: [
                for (final (index, child) in children.indexed) ...[
                  if (index > 0)
                    Padding(
                      padding: const EdgeInsets.only(
                        left: SettingsListRow.labelInset,
                      ),
                      child: Divider(
                        height: 1,
                        thickness: 1,
                        color: ink.withValues(alpha: .08),
                      ),
                    ),
                  child,
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
