import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/features/settings/provider/settings_providers.dart';

/// The accent colours as dots in a settings row; the chosen one is a
/// little smaller and wears a ring.
class SettingsAccentDots extends StatelessWidget {
  const SettingsAccentDots({
    super.key,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
  });

  final AppAccentTone selected;
  final String Function(AppAccentTone tone) labelOf;
  final ValueChanged<AppAccentTone> onSelected;

  @override
  Widget build(BuildContext context) {
    final ink = LinkVaultThemeTokens.ink(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        for (final tone in AppAccentTone.values)
          Tooltip(
            message: labelOf(tone),
            child: Semantics(
              button: true,
              selected: tone == selected,
              label: labelOf(tone),
              excludeSemantics: true,
              child: InkResponse(
                key: ValueKey('settings-accent-${tone.name}'),
                onTap: () => onSelected(tone),
                radius: 18,
                child: SizedBox.square(
                  dimension: 32,
                  child: Center(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 26,
                      height: 26,
                      padding: EdgeInsets.all(tone == selected ? 2 : 1),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          width: 2,
                          color: tone == selected ? ink : Colors.transparent,
                        ),
                      ),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Color(tone.colorValue),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
