import 'package:flutter/material.dart';

import 'package:linkvault/shared/presentation/widgets/compact_pill_button.dart';

class AddCollectionSaveButton extends StatelessWidget {
  const AddCollectionSaveButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return CompactPillButton(
      key: const Key('save-collection-button'),
      label: label,
      height: 46,
      expand: true,
      onPressed: onPressed,
    );
  }
}
