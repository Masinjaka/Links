import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/features/add_link/domain/normalized_url.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/widgets/compact_pill_button.dart';

/// Empty card shown until there is a link, where the link's card will
/// appear, with pasting as the one obvious move.
class AddLinkPasteCard extends StatefulWidget {
  const AddLinkPasteCard({super.key, required this.onPasted});

  /// Receives the pasted link (only real links are passed on).
  final ValueChanged<String> onPasted;

  static const height = 300.0;

  @override
  State<AddLinkPasteCard> createState() => _AddLinkPasteCardState();
}

class _AddLinkPasteCardState extends State<AddLinkPasteCard> {
  String? _message;

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim() ?? '';
    if (!mounted) return;
    if (text.isEmpty || bookmarkUrlError(text) != null) {
      setState(() {
        _message = linkVaultLocalizationsOf(context).nothingToPaste;
      });
      return;
    }
    setState(() => _message = null);
    widget.onPasted(text);
  }

  @override
  Widget build(BuildContext context) {
    final strings = linkVaultLocalizationsOf(context);
    final textTheme = Theme.of(context).textTheme;
    final ink = LinkVaultThemeTokens.ink(context);
    final primary = LinkVaultThemeTokens.primary(context);
    final secondary = LinkVaultThemeTokens.secondaryInk(context);
    final message = _message;
    return Container(
      key: const Key('add-link-paste-card'),
      height: AddLinkPasteCard.height,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: ink.withValues(alpha: .07),
        borderRadius: BorderRadius.circular(28),
      ),
      child: DecoratedBox(
        // A faint sheen, so the empty card reads as glass.
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(21),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              ink.withValues(alpha: .06),
              ink.withValues(alpha: 0),
              ink.withValues(alpha: 0),
              ink.withValues(alpha: .05),
            ],
            stops: const [0, .4, .6, 1],
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 34,
                  backgroundColor: primary.withValues(alpha: .18),
                  child: Icon(Icons.link_rounded, size: 32, color: primary),
                ),
                const SizedBox(height: 16),
                Text(strings.pasteLinkTitle, style: textTheme.headlineSmall),
                const SizedBox(height: 6),
                Text(
                  strings.pasteLinkHint,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(color: secondary),
                ),
                const SizedBox(height: 18),
                CompactPillButton(
                  key: const Key('add-link-paste-button'),
                  label: strings.paste,
                  icon: Icons.content_paste_rounded,
                  height: 44,
                  onPressed: _paste,
                ),
                if (message != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    message,
                    key: const Key('add-link-paste-message'),
                    style: textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
