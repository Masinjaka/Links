import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';

enum CompactPillTone { primary, ink, surface, plain, outline }

/// Compact, fully rounded action button (Spotify style): a short pill with
/// a bold label, an optional leading icon and a slight press-down scale.
/// `primary` is the accent fill, `ink` the high-contrast fill, `surface` a
/// soft neutral fill, `plain` the page colour (for tinted cards) and
/// `outline` a quiet bordered pill for secondary actions.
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
    this.collapseToIcon = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final CompactPillTone tone;
  final double height;
  final bool expand;

  /// Shows a small spinner in place of the icon and ignores taps.
  final bool busy;

  /// When the label doesn't fit the room given, shows a round button with
  /// just the icon (the label becomes its tooltip) instead of cutting it.
  final bool collapseToIcon;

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
    if (!widget.collapseToIcon || widget.icon == null || widget.expand) {
      return _pill(context, collapsed: false);
    }
    return LayoutBuilder(
      builder: (context, box) =>
          _pill(context, collapsed: box.maxWidth < _fullWidth(context)),
    );
  }

  /// Width of the pill with its icon and whole label on one line.
  double _fullWidth(BuildContext context) {
    final painter = TextPainter(
      text: TextSpan(text: widget.label, style: _labelStyle(context, null)),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final label = painter.width.ceilToDouble();
    painter.dispose();
    return widget.height * .9 + _iconSize + 8 + label;
  }

  /// Large calls to action (48+ tall) read like Spotify's primary buttons.
  bool get _large => widget.height >= 48;

  /// Fixed sizes, as on Android and Spotify: the label doesn't grow with
  /// the pill's height (14sp, 16sp on large buttons; icons 18/20dp).
  double get _iconSize => _large ? 20 : 18;

  TextStyle? _labelStyle(BuildContext context, Color? color) {
    return Theme.of(context).textTheme.labelLarge?.copyWith(
      color: color,
      fontSize: _large ? 16 : 14,
      fontWeight: FontWeight.w700,
      letterSpacing: .1,
    );
  }

  Widget _pill(BuildContext context, {required bool collapsed}) {
    final enabled = widget.onPressed != null && !widget.busy;
    final (toneBackground, toneForeground) = switch (widget.tone) {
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
      CompactPillTone.plain => (
        LinkVaultThemeTokens.background(context),
        LinkVaultThemeTokens.ink(context),
      ),
      CompactPillTone.outline => (
        Colors.transparent,
        LinkVaultThemeTokens.ink(context),
      ),
    };
    // Disabled: a quiet neutral pill rather than a faded accent.
    final disabled = widget.onPressed == null;
    final ink = LinkVaultThemeTokens.ink(context);
    final background = disabled && widget.tone != CompactPillTone.outline
        ? ink.withValues(alpha: .1)
        : toneBackground;
    final foreground = disabled
        ? LinkVaultThemeTokens.secondaryInk(context, alpha: .5)
        : toneForeground;
    final iconSize = _iconSize;
    final leading = widget.busy
        ? SizedBox.square(
            dimension: iconSize * .85,
            child: CircularProgressIndicator(strokeWidth: 2, color: foreground),
          )
        : widget.icon == null
        ? null
        : Icon(widget.icon, size: iconSize, color: foreground);
    final pill = Semantics(
      button: true,
      enabled: enabled,
      label: collapsed ? widget.label : null,
      child: AnimatedScale(
        scale: _pressed ? .96 : 1,
        duration: const Duration(milliseconds: 90),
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
            child: collapsed
                ? SizedBox.square(
                    dimension: widget.height,
                    child: Center(child: leading),
                  )
                : SizedBox(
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
                              style: _labelStyle(context, foreground),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
    return collapsed ? Tooltip(message: widget.label, child: pill) : pill;
  }
}
