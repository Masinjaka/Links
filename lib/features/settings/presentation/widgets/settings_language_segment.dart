import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/features/settings/provider/settings_providers.dart';

/// The app's languages side by side in one frosted track; the chosen one
/// is filled with the accent.
class SettingsLanguageSegment extends StatelessWidget {
  const SettingsLanguageSegment({
    super.key,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
  });

  final AppLanguage selected;
  final String Function(AppLanguage language) labelOf;
  final ValueChanged<AppLanguage> onSelected;

  static const _order = [
    AppLanguage.english,
    AppLanguage.french,
    AppLanguage.malagasy,
  ];

  @override
  Widget build(BuildContext context) {
    final accent = LinkVaultThemeTokens.primary(context);
    final textTheme = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: LinkVaultThemeTokens.ink(context).withValues(alpha: .08),
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            for (final language in _order)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: language == selected,
                  child: Material(
                    key: ValueKey('settings-language-${language.name}'),
                    color: language == selected ? accent : Colors.transparent,
                    shape: const StadiumBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => onSelected(language),
                      child: SizedBox(
                        height: 38,
                        child: Center(
                          child: Text(
                            labelOf(language),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelLarge?.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: language == selected
                                  ? LinkVaultThemeTokens.onPrimary(context)
                                  : LinkVaultThemeTokens.secondaryInk(context),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
