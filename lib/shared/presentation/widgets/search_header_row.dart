import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

/// Builds the search field of a [SearchHeaderRow] around its [focusNode].
typedef SearchFieldBuilder =
    Widget Function(BuildContext context, FocusNode focusNode);

/// Header row of a library page: the title, a round search button and an
/// optional [action]. The button grows into the search field when tapped
/// (and stays open while [searchActive]), pushing the title out of the row.
class SearchHeaderRow extends StatefulWidget {
  const SearchHeaderRow({
    super.key,
    required this.title,
    required this.search,
    this.searchActive = false,
    this.replacement,
    this.action,
  });

  static const double height = 44;

  final Widget title;
  final SearchFieldBuilder search;

  /// A search is applied, so the field stays open without focus.
  final bool searchActive;

  /// Shown beside the title instead of the search and [action] (e.g. the
  /// selection controls).
  final Widget? replacement;
  final Widget? action;

  @override
  State<SearchHeaderRow> createState() => _SearchHeaderRowState();
}

class _SearchHeaderRowState extends State<SearchHeaderRow>
    with SingleTickerProviderStateMixin {
  static const _button = SearchHeaderRow.height;
  static const _gap = 12.0;

  final _focus = FocusNode();
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    value: widget.searchActive ? 1 : 0,
  );
  late final _expansion = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );

  bool get _open => _focus.hasFocus || widget.searchActive;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_sync);
  }

  @override
  void didUpdateWidget(SearchHeaderRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchActive != widget.searchActive) _sync();
  }

  @override
  void dispose() {
    _focus.dispose();
    _expansion.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _sync() {
    if (!mounted) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = _open ? 1 : 0;
    } else {
      _open ? _controller.forward() : _controller.reverse();
    }
    // The tap target over the round button follows the open state.
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final replacement = widget.replacement;
    final action = widget.action;
    return SizedBox(
      height: SearchHeaderRow.height,
      child: Row(
        children: [
          Expanded(
            child: replacement == null
                ? LayoutBuilder(builder: _searchArea)
                : _withTitle(replacement),
          ),
          if (action != null && replacement == null) ...[
            const SizedBox(width: 10),
            action,
          ],
        ],
      ),
    );
  }

  Widget _title() => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.centerLeft,
    child: widget.title,
  );

  Widget _withTitle(Widget replacement) => LayoutBuilder(
    builder: (context, box) => Row(
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: box.maxWidth * .45),
          child: _title(),
        ),
        const SizedBox(width: 14),
        Expanded(child: replacement),
      ],
    ),
  );

  Widget _searchArea(BuildContext context, BoxConstraints box) {
    final room = box.maxWidth;
    // Built once per layout, so animation frames only move and clip them.
    final title = _title();
    final field = ClipRRect(
      borderRadius: BorderRadius.circular(_button / 2),
      child: OverflowBox(
        alignment: Alignment.centerLeft,
        minWidth: room,
        maxWidth: room,
        child: widget.search(context, _focus),
      ),
    );
    final opener = Semantics(
      button: true,
      label: MaterialLocalizations.of(context).searchFieldLabel,
      child: GestureDetector(
        key: const Key('search-header-open'),
        behavior: HitTestBehavior.opaque,
        onTap: _focus.requestFocus,
      ),
    );
    return AnimatedBuilder(
      animation: _expansion,
      builder: (context, _) {
        final t = _expansion.value;
        final width = lerpDouble(_button, room, t)!;
        return ClipRect(
          child: Stack(
            children: [
              Positioned(
                left: _button - width,
                top: 0,
                bottom: 0,
                width: (room - _button - _gap).clamp(0, room),
                child: IgnorePointer(
                  ignoring: t > 0,
                  child: Opacity(opacity: 1 - t, child: title),
                ),
              ),
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                width: width,
                child: Stack(
                  fit: StackFit.expand,
                  children: [field, if (!_open) opener],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
