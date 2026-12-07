import 'package:flutter/widgets.dart';

/// One choice of a choice sheet: its value, its name, an optional line
/// under the name and an optional picture before it.
class ChoiceOption<T> {
  const ChoiceOption({
    required this.value,
    required this.label,
    this.subtitle,
    this.leading,
    this.key,
  });

  final T value;
  final String label;
  final String? subtitle;
  final Widget? leading;

  /// Key of the option's row, for tests and lookups.
  final Key? key;
}
