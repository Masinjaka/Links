import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:linkvault/app/linkvault_theme.dart';

class OtpCodeField extends StatelessWidget {
  const OtpCodeField({
    super.key,
    required this.controller,
    required this.label,
    required this.readOnly,
    required this.onSubmitted,
  });

  static const length = 6;

  final TextEditingController controller;
  final String label;
  final bool readOnly;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = LinkVaultThemeTokens.ink(context);
    final surface = LinkVaultThemeTokens.surface(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(child: Text(label, style: theme.textTheme.labelLarge)),
        const SizedBox(height: 8),
        Focus(
          canRequestFocus: false,
          skipTraversal: true,
          child: Builder(
            builder: (context) {
              final focused = Focus.of(context).hasFocus;
              return SizedBox(
                height: 54,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ExcludeSemantics(
                      child: ValueListenableBuilder<TextEditingValue>(
                        valueListenable: controller,
                        builder: (context, value, _) {
                          final code = value.text;
                          final caret = value.selection.extentOffset;
                          final activeIndex = (caret < 0 ? code.length : caret)
                              .clamp(0, length - 1);
                          return Row(
                            textDirection: TextDirection.ltr,
                            spacing: 6,
                            children: [
                              for (var index = 0; index < length; index++)
                                Expanded(
                                  child: DecoratedBox(
                                    key: ValueKey('otp-slot-$index'),
                                    decoration: BoxDecoration(
                                      color: surface,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: focused && activeIndex == index
                                            ? ink
                                            : ink.withValues(alpha: .18),
                                        width: focused && activeIndex == index
                                            ? 2
                                            : 1,
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        index < code.length ? code[index] : '',
                                        style: theme.textTheme.headlineMedium,
                                        maxLines: 1,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ),
                    Semantics(
                      label: label,
                      child: TextField(
                        controller: controller,
                        readOnly: readOnly,
                        autofocus: true,
                        textDirection: TextDirection.ltr,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.oneTimeCode],
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(length),
                        ],
                        // No decorator: the slots are the visuals, and the
                        // page's focused input border must not paint on top.
                        decoration: null,
                        style: const TextStyle(color: Colors.transparent),
                        showCursor: false,
                        onSubmitted: onSubmitted,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
