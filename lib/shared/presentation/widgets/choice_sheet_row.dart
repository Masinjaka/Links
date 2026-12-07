import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/shared/presentation/widgets/choice_option.dart';

/// One row of a choice sheet: the option's picture, name and line under
/// it, and a radio that is filled and checked for the current choice.
/// Tapping it closes the sheet with the option's value.
class ChoiceSheetRow<T> extends StatelessWidget {
  const ChoiceSheetRow({
    super.key,
    required this.option,
    required this.selected,
  });

  final ChoiceOption<T> option;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final primary = LinkVaultThemeTokens.primary(context);
    final subtitle = option.subtitle;
    return Semantics(
      selected: selected,
      child: Material(
        color: selected ? primary.withValues(alpha: .1) : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.of(context).pop(option.value),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(
                children: [
                  if (option.leading != null) ...[
                    option.leading!,
                    const SizedBox(width: 14),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          option.label,
                          style: textTheme.bodyLarge?.copyWith(
                            fontWeight: selected
                                ? FontWeight.w800
                                : FontWeight.w600,
                          ),
                        ),
                        if (subtitle != null)
                          Text(
                            subtitle,
                            style: textTheme.bodySmall?.copyWith(
                              color: LinkVaultThemeTokens.secondaryInk(context),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  _radio(context, selected, primary),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _radio(BuildContext context, bool selected, Color primary) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? primary : null,
        border: selected
            ? null
            : Border.all(
                width: 2,
                color: LinkVaultThemeTokens.secondaryInk(context, alpha: .4),
              ),
      ),
      child: selected
          ? Icon(
              Icons.check_rounded,
              size: 15,
              color: LinkVaultThemeTokens.onPrimary(context),
            )
          : null,
    );
  }
}
