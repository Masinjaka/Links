import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';

/// Text that is edited in place, Notion style: it reads like plain text,
/// tapping it puts the caret there, and it saves when focus leaves or the
/// keyboard is submitted. An empty value restores the previous text.
class InlineEditField extends StatefulWidget {
  const InlineEditField({
    super.key,
    required this.value,
    required this.onSave,
    required this.semanticLabel,
    this.style,
    this.textAlign = TextAlign.start,
    this.maxLines = 3,
    this.keyboardType,
    this.fieldKey,
    this.autofocus = false,
    this.onDone,
  });

  final String value;
  final Future<void> Function(String value) onSave;
  final String semanticLabel;
  final TextStyle? style;
  final TextAlign textAlign;
  final int maxLines;
  final TextInputType? keyboardType;
  final Key? fieldKey;
  final bool autofocus;

  /// Called once editing ends (focus left), after any save.
  final VoidCallback? onDone;

  @override
  State<InlineEditField> createState() => _InlineEditFieldState();
}

class _InlineEditFieldState extends State<InlineEditField> {
  late final _controller = TextEditingController(text: widget.value);
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(InlineEditField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_focus.hasFocus && widget.value != _controller.text) {
      _controller.text = widget.value;
    }
  }

  @override
  void dispose() {
    _focus
      ..removeListener(_onFocusChanged)
      ..dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (_focus.hasFocus) return;
    _commit();
    widget.onDone?.call();
  }

  void _commit() {
    final next = _controller.text.trim();
    if (next.isEmpty) {
      _controller.text = widget.value;
      return;
    }
    if (next != widget.value) widget.onSave(next);
  }

  @override
  Widget build(BuildContext context) {
    final accent = LinkVaultThemeTokens.primary(context);
    return Semantics(
      label: widget.semanticLabel,
      textField: true,
      child: TextField(
        key: widget.fieldKey,
        controller: _controller,
        focusNode: _focus,
        autofocus: widget.autofocus,
        style: widget.style,
        textAlign: widget.textAlign,
        minLines: 1,
        maxLines: widget.maxLines,
        keyboardType: widget.keyboardType ?? TextInputType.text,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _focus.unfocus(),
        onTapOutside: (_) => _focus.unfocus(),
        cursorColor: accent,
        decoration: InputDecoration(
          isDense: true,
          filled: false,
          contentPadding: const EdgeInsets.symmetric(vertical: 4),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
        ),
      ),
    );
  }
}
