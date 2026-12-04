import 'package:flutter/material.dart';
import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';

/// Search field of a library list. When given a [query] it follows it, so
/// clearing the search elsewhere (from the empty state) empties the field.
class FeedSearchStrip extends StatefulWidget {
  const FeedSearchStrip({
    super.key,
    this.query,
    this.focusNode,
    required this.onChanged,
  });

  final String? query;
  final FocusNode? focusNode;
  final ValueChanged<String> onChanged;

  @override
  State<FeedSearchStrip> createState() => _FeedSearchStripState();
}

class _FeedSearchStripState extends State<FeedSearchStrip> {
  late final _controller = TextEditingController(text: widget.query);

  @override
  void didUpdateWidget(FeedSearchStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    final query = widget.query;
    if (query != null && query != _controller.text) _controller.text = query;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onChanged('');
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final ink = LinkVaultThemeTokens.ink(context);
    final localizations = linkVaultLocalizationsOf(context);

    return Container(
      height: 44,
      // The icon sits centred in the first 44px, so the strip can also be
      // shown clipped to a round search button.
      padding: const EdgeInsets.only(left: 12, right: 4),
      decoration: BoxDecoration(
        color: LinkVaultThemeTokens.surface(context),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Icon(Icons.search_rounded, color: ink, size: 21),
          const SizedBox(width: 14),
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: widget.focusNode,
              onTapOutside: (_) {
                FocusManager.instance.primaryFocus?.unfocus();
              },
              onChanged: widget.onChanged,
              style: textTheme.bodyLarge?.copyWith(color: ink),
              decoration: InputDecoration(hintText: localizations.search),
            ),
          ),
          ValueListenableBuilder(
            valueListenable: _controller,
            builder: (context, value, _) => value.text.isEmpty
                ? const SizedBox(width: 12)
                : IconButton(
                    key: const Key('feed-search-clear'),
                    tooltip: localizations.clearSearch,
                    onPressed: _clear,
                    icon: Icon(Icons.cancel_rounded, color: ink, size: 18),
                  ),
          ),
        ],
      ),
    );
  }
}
