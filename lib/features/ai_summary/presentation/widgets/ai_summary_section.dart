import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/features/ai_summary/presentation/widgets/ai_summary_expandable_text.dart';
import 'package:linkvault/features/ai_summary/presentation/widgets/ai_summary_heading.dart';
import 'package:linkvault/features/ai_summary/presentation/widgets/ai_summary_loading_lines.dart';
import 'package:linkvault/features/ai_summary/presentation/widgets/ai_summary_message.dart';
import 'package:linkvault/features/ai_summary/presentation/widgets/ai_summary_prompt.dart';
import 'package:linkvault/features/ai_summary/provider/ai_summary_providers.dart';
import 'package:linkvault/features/cloud_sync/provider/cloud_sync_providers.dart';
import 'package:linkvault/features/feed/repository/link_entities.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/widgets/app_toaster.dart';
import 'package:linkvault/shared/presentation/widgets/compact_pill_button.dart';

/// The link's one summary: the AI TL;DR once generated (signed-in, online
/// users, cached with the link), otherwise the page's own [fallback]
/// description with the action that gets the TL;DR.
class AiSummarySection extends ConsumerStatefulWidget {
  const AiSummarySection({
    super.key,
    required this.link,
    this.fallback = '',
    this.label,
  });

  final LinkWithTags link;
  final String fallback;

  /// Set for the card look (link details): a frosted card, the heading in
  /// [label], and the text cut at three lines with Show more.
  final Color? label;

  @override
  ConsumerState<AiSummarySection> createState() => _AiSummarySectionState();
}

class _AiSummarySectionState extends ConsumerState<AiSummarySection> {
  var _loading = false;

  /// The last try failed: the action stays so it can be tried again.
  var _failed = false;

  Future<void> _generate() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      await ref
          .read(aiSummaryServiceProvider)
          .generate(
            widget.link,
            language: Localizations.localeOf(context).languageCode,
          );
    } catch (error) {
      _failed = true;
      if (mounted) showErrorToast(context, error);
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final sync = ref.watch(cloudSyncProvider);
    // Builds without a key (or cloud sync) just show the description.
    if (!ref.watch(geminiConfigurationProvider).isConfigured || sync == null) {
      return _section(context, ai: '', action: null);
    }
    return ListenableBuilder(
      listenable: sync,
      builder: (context, _) {
        final ai = widget.link.preview?.aiSummary?.trim() ?? '';
        final Widget? action = sync.user == null
            ? _signIn(context)
            : (ai.isEmpty || _failed ? _generateAction(context) : null);
        return _section(context, ai: ai, action: action);
      },
    );
  }

  Widget _section(
    BuildContext context, {
    required String ai,
    required Widget? action,
  }) {
    final text = linkVaultLocalizationsOf(context);
    final showsAi = ai.isNotEmpty && !_loading;
    final body = showsAi ? ai : widget.fallback;
    if (!_loading && body.isEmpty && action == null) {
      return const SizedBox.shrink();
    }
    final card = widget.label != null;
    final column = Column(
      key: const Key('ai-summary-section'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AiSummaryHeading(
          title: showsAi || _loading ? text.aiSummaryTitle : text.summary,
          ai: showsAi || _loading,
          color: widget.label,
          trailing: showsAi && action == null ? _regenerate(context) : null,
        ),
        if (!card) const SizedBox(height: 4),
        if (_loading) ...[
          const AiSummaryLoadingLines(),
          if (card) AiSummaryMessage(text.aiSummaryLoading),
        ] else if (body.isNotEmpty && card)
          AiSummaryExpandableText(
            body,
            key: showsAi ? const Key('ai-summary-text') : null,
          )
        else if (body.isNotEmpty)
          SelectableText(
            body,
            key: showsAi ? const Key('ai-summary-text') : null,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: LinkVaultThemeTokens.ink(context),
              height: 1.4,
            ),
          ),
        if (action != null && !_loading) ...[
          const SizedBox(height: 10),
          action,
        ],
      ],
    );
    if (!card) return column;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: LinkVaultThemeTokens.ink(context).withValues(alpha: .06),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        child: column,
      ),
    );
  }

  Widget _signIn(BuildContext context) {
    final text = linkVaultLocalizationsOf(context);
    return AiSummaryPrompt(
      message: text.aiSummarySignIn,
      action: CompactPillButton(
        key: const Key('ai-summary-sign-in'),
        label: text.cloudSignIn,
        icon: Icons.login_rounded,
        tone: CompactPillTone.ink,
        height: 34,
        onPressed: () => context.push('/login'),
      ),
    );
  }

  Widget _generateAction(BuildContext context) {
    final text = linkVaultLocalizationsOf(context);
    return AiSummaryPrompt(
      action: CompactPillButton(
        key: const Key('ai-summary-generate'),
        label: text.aiSummaryGenerate,
        icon: Icons.auto_awesome_rounded,
        height: 34,
        onPressed: _generate,
      ),
    );
  }

  Widget _regenerate(BuildContext context) {
    return TextButton(
      key: const Key('ai-summary-regenerate'),
      onPressed: _generate,
      style: TextButton.styleFrom(
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
      child: Text(linkVaultLocalizationsOf(context).aiSummaryRegenerate),
    );
  }
}
