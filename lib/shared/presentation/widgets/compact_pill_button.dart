import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';

enum CompactPillTone { primary, ink, surface, outline }

/// Compact, fully rounded action button (Spotify style): a short pill with
/// a bold label, an optional leading icon and a slight press-down scale.
/// `primary` is the accent fill, `ink` the high-contrast fill, `surface` a
/// soft neutral fill and `outline` a quiet bordered pill for secondary
/// actions.
class CompactPillButton extends StatefulWidget {
  const CompactPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.tone = CompactPillTone.primary,
    this.height = 40,
    this.expand = false,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final CompactPillTone tone;
  final double height;
  final bool expand;

  /// Shows a small spinner in place of the icon and ignores taps.
  final bool busy;

  @override
  State<CompactPillButton> createState() => _CompactPillButtonState();
}

class _CompactPillButtonState extends State<CompactPillButton> {
  var _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null && !widget.busy;
    final (background, foreground) = switch (widget.tone) {
      CompactPillTone.primary => (
        LinkVaultThemeTokens.primary(context),
        LinkVaultThemeTokens.onPrimary(context),
      ),
      CompactPillTone.ink => (
        LinkVaultThemeTokens.ink(context),
        LinkVaultThemeTokens.onInk(context),
      ),
      CompactPillTone.surface => (
        LinkVaultThemeTokens.surface(context),
        LinkVaultThemeTokens.ink(context),
      ),
      CompactPillTone.outline => (
        Colors.transparent,
        LinkVaultThemeTokens.ink(context),
      ),
    };
    final iconSize = widget.height * .45;
    final leading = widget.busy
        ? SizedBox.square(
            dimension: iconSize * .85,
            child: CircularProgressIndicator(strokeWidth: 2, color: foreground),
          )
        : widget.icon == null
        ? null
        : Icon(widget.icon, size: iconSize, color: foreground);
    return Semantics(
      button: true,
      enabled: enabled,
      child: AnimatedScale(
        scale: _pressed ? .96 : 1,
        duration: const Duration(milliseconds: 90),
        child: Opacity(
          opacity: widget.onPressed == null ? .45 : 1,
          child: Material(
            color: background,
            shape: StadiumBorder(
              side: widget.tone == CompactPillTone.outline
                  ? BorderSide(
                      color: LinkVaultThemeTokens.secondaryInk(
                        context,
                        alpha: .35,
                      ),
                    )
                  : BorderSide.none,
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: enabled ? widget.onPressed : null,
              onHighlightChanged: _setPressed,
              child: SizedBox(
                height: widget.height,
                width: widget.expand ? double.infinity : null,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: widget.height * .45,
                  ),
                  child: Row(
                    mainAxisSize: widget.expand
                        ? MainAxisSize.max
                        : MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (leading != null) ...[
                        leading,
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: Text(
                          widget.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(
                                color: foreground,
                                fontSize: widget.height * .36,
                                fontWeight: FontWeight.w800,
                                letterSpacing: .2,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
