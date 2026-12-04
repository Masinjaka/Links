import 'package:flutter/material.dart';

import 'package:linkvault/features/add_link/presentation/widget/add_link_domain_chip.dart';
import 'package:linkvault/features/add_link/presentation/widget/add_link_url_field.dart';

/// The link's address: a field while it is empty, being typed or wrong,
/// and a compact domain chip once it is a real link. Tapping the chip
/// brings the field back to edit it.
class AddLinkUrlArea extends StatefulWidget {
  const AddLinkUrlArea({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.resolved,
    this.errorText,
    this.iconUrl,
    this.accent,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  /// The address is a real link (its card is showing).
  final bool resolved;
  final String? errorText;

  /// Site icon and picture colour, shown on the chip.
  final String? iconUrl;
  final Color? accent;

  @override
  State<AddLinkUrlArea> createState() => _AddLinkUrlAreaState();
}

class _AddLinkUrlAreaState extends State<AddLinkUrlArea> {
  final _focus = FocusNode();
  var _editing = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (!_focus.hasFocus) _editing = false;
    setState(() {});
  }

  void _edit() {
    setState(() => _editing = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final chip =
        widget.resolved &&
        widget.errorText == null &&
        !_editing &&
        !_focus.hasFocus;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topLeft,
        children: [...previous, ?current],
      ),
      child: chip
          ? AddLinkDomainChip(
              key: const ValueKey('add-link-domain-chip'),
              url: widget.controller.text,
              iconUrl: widget.iconUrl,
              accent: widget.accent,
              onTap: _edit,
            )
          : AddLinkUrlField(
              key: const ValueKey('add-link-url-field'),
              controller: widget.controller,
              focusNode: _focus,
              onChanged: widget.onChanged,
              errorText: widget.errorText,
            ),
    );
  }
}
