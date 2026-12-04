import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/core/text/stored_text.dart';
import 'package:linkvault/features/feed/presentation/widgets/link_card_display_formatters.dart';
import 'package:linkvault/features/feed/presentation/widgets/link_cover_fallback.dart';
import 'package:linkvault/features/feed/repository/link_entities.dart';
import 'package:linkvault/shared/presentation/formatters/display_text.dart';
import 'package:linkvault/shared/presentation/widgets/network_cover_image.dart';

/// A link's cover and title in the new collection's link rail; picked ones
/// are ringed in the accent with a check.
class CollectionLinkRailTile extends StatelessWidget {
  const CollectionLinkRailTile({
    super.key,
    required this.link,
    required this.picked,
    required this.onTap,
  });

  final LinkWithTags link;
  final bool picked;
  final VoidCallback onTap;

  static const size = 64.0;

  @override
  Widget build(BuildContext context) {
    final item = link.link;
    final primary = LinkVaultThemeTokens.primary(context);
    final title = item.title.cleanLine.sentenceDisplayText;
    return Semantics(
      button: true,
      selected: picked,
      label: title,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: size,
          child: Column(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: SizedBox.square(
                      dimension: size,
                      child: NetworkCoverImage(
                        url: linkPreviewImageUrl(link),
                        fallback: LinkCoverFallback(
                          domain: item.domain,
                          iconUrl: item.faviconUrl,
                        ),
                      ),
                    ),
                  ),
                  if (picked) ...[
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: primary, width: 2.5),
                        ),
                      ),
                    ),
                    Positioned(
                      top: -5,
                      right: -5,
                      child: CircleAvatar(
                        radius: 10,
                        backgroundColor: primary,
                        child: Icon(
                          Icons.check_rounded,
                          size: 14,
                          color: LinkVaultThemeTokens.onPrimary(context),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 6),
              ExcludeSemantics(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: picked
                        ? LinkVaultThemeTokens.ink(context)
                        : LinkVaultThemeTokens.secondaryInk(context),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
