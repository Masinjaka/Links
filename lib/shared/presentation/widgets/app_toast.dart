import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';

/// Whether a toast reports a problem or confirms something.
enum AppToastTone { error, info }

/// The toast's look: an ink card with a status icon, up to three lines
/// of text and an optional action button. It reads as a live region so screen readers announce it.
class AppToast extends StatelessWidget {
  const AppToast({
    super.key,
    required this.message,
    this.tone = AppToastTone.error,
    this.onDismiss,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final AppToastTone tone;
  final VoidCallback? onDismiss;

  /// An optional button at the end, such as Undo.
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final onInk = LinkVaultThemeTokens.onInk(context);
    final (icon, color) = switch (tone) {
      AppToastTone.error => (
        Icons.error_outline_rounded,
        LinkVaultColors.destructive,
      ),
      AppToastTone.info => (
        Icons.check_circle_outline_rounded,
        LinkVaultColors.success,
      ),
    };
    return Semantics(
      liveRegion: true,
      container: true,
      child: Material(
        key: const Key('app-toast'),
        color: LinkVaultThemeTokens.ink(context),
        elevation: 6,
        shadowColor: Colors.black.withValues(alpha: .3),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onDismiss,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              14,
              12,
              actionLabel == null ? 16 : 6,
              12,
            ),
            child: Row(
              children: [
                Icon(icon, size: 22, color: color),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    message,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: onInk,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                    ),
                  ),
                ),
                if (actionLabel case final label?) ...[
                  const SizedBox(width: 8),
                  TextButton(
                    key: const Key('app-toast-action'),
                    onPressed: onAction,
                    style: TextButton.styleFrom(
                      foregroundColor: LinkVaultThemeTokens.primary(context),
                      textStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                      minimumSize: const Size(48, 36),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    child: Text(label),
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
