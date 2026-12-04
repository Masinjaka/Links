import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:linkvault/core/text/stored_text.dart';
import 'package:linkvault/features/add_link/domain/link_host.dart';
import 'package:linkvault/features/add_link/presentation/widget/add_link_card_details.dart';
import 'package:linkvault/features/add_link/repository/add_link_metadata.dart';
import 'package:linkvault/features/feed/presentation/widgets/link_cover_fallback.dart';
import 'package:linkvault/shared/presentation/formatters/display_text.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_card_shell.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_item_state.dart';
import 'package:linkvault/shared/presentation/widgets/network_cover_image.dart';

/// The link being added, drawn exactly like the focused card of the list
/// (and tinted with its picture's [accent]). It appears as soon as the
/// address is a link, titled with the domain, and fills in as the page's
/// details arrive.
class AddLinkSpotlightCard extends StatelessWidget {
  const AddLinkSpotlightCard({
    super.key,
    required this.preview,
    required this.rawUrl,
    this.accent,
  });

  final AsyncValue<AddLinkMetadata?> preview;
  final String rawUrl;
  final Color? accent;

  static const height = 330.0;

  static void _stay() {}

  @override
  Widget build(BuildContext context) {
    final metadata = switch (preview) {
      AsyncData(:final value) => value,
      _ => null,
    };
    final host = linkHostOf(metadata?.host ?? rawUrl);
    final title = metadata?.title.cleanLine ?? '';
    return SizedBox(
      key: const Key('add-link-metadata-card'),
      height: height,
      child: FocusCardShell(
        state: FocusItemState(
          focus: 1,
          shrink: 0,
          onFocus: _stay,
          accent: accent,
        ),
        title: title.isEmpty ? host : title.sentenceDisplayText,
        onOpen: null,
        media: NetworkCoverImage(
          url: metadata?.imageUrl,
          fallback: LinkCoverFallback(
            domain: host,
            iconUrl: metadata?.siteIconUrl,
          ),
        ),
        details: AddLinkCardDetails(preview: preview, host: host),
      ),
    );
  }
}
