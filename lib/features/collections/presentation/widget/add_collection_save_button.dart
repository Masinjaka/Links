import 'package:flutter/material.dart';

import 'package:linkvault/shared/presentation/widgets/compact_pill_button.dart';

class AddCollectionSaveButton extends StatelessWidget {
  const AddCollectionSaveButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return CompactPillButton(
      key: const Key('save-collection-button'),
      label: label,
      icon: icon,
      busy: busy,
      height: 52,
      expand: true,
      onPressed: onPressed,
    );
  }
}
