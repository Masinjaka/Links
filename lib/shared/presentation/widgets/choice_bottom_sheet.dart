import 'package:flutter/material.dart';

import 'package:linkvault/shared/presentation/widgets/choice_option.dart';
import 'package:linkvault/shared/presentation/widgets/choice_sheet_row.dart';
import 'package:linkvault/shared/presentation/widgets/library_bottom_sheet.dart';

export 'package:linkvault/shared/presentation/widgets/choice_option.dart';

/// Opens a sheet to pick one of [options]; the current one is tinted and
/// checked. Returns the picked value, or null when dismissed.
Future<T?> showChoiceSheet<T>({
  required BuildContext context,
  required String title,
  required T selected,
  required List<ChoiceOption<T>> options,
  Key surfaceKey = const Key('choice-bottom-sheet'),
}) {
  return showLibraryBottomSheet<T>(
    context: context,
    surfaceKey: surfaceKey,
    handleSpacing: 14,
    builder: (_) => ChoiceBottomSheet<T>(
      title: title,
      selected: selected,
      options: options,
    ),
  );
}

class ChoiceBottomSheet<T> extends StatelessWidget {
  const ChoiceBottomSheet({
    super.key,
    required this.title,
    required this.selected,
    required this.options,
  });

  final String title;
  final T selected;
  final List<ChoiceOption<T>> options;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 28 + bottomInset),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 10),
            child: Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          for (final option in options) ...[
            ChoiceSheetRow<T>(
              key: option.key,
              option: option,
              selected: option.value == selected,
            ),
            const SizedBox(height: 4),
          ],
        ],
      ),
    );
  }
}
