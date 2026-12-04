import 'package:flutter/material.dart';

import 'package:linkvault/features/ai_summary/presentation/widgets/ai_summary_message.dart';

/// An optional explanation above a single compact action.
class AiSummaryPrompt extends StatelessWidget {
  const AiSummaryPrompt({super.key, this.message, required this.action});

  final String? message;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (message != null) ...[
          AiSummaryMessage(message!),
          const SizedBox(height: 10),
        ],
        action,
      ],
    );
  }
}
