import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/core/text/stored_text.dart';
import 'package:linkvault/features/feed/presentation/widgets/link_card_display_formatters.dart';
import 'package:linkvault/features/feed/presentation/widgets/link_cover_fallback.dart';
import 'package:linkvault/features/feed/repository/link_entities.dart';
import 'package:linkvault/shared/presentation/formatters/display_text.dart';
import 'package:linkvault/shared/presentation/widgets/network_cover_image.dart';

/// A large link card of the new collection's shortlist: its thumbnail,
/// title and site. Picked ones are ringed in the accent with a check.
class CollectionLinkShortlistCard extends StatelessWidget {
  const CollectionLinkShortlistCard({
    super.key,
    required this.link,
    required this.picked,
    required this.width,
    required this.onTap,
  });

  final LinkWithTags link;
  final bool picked;
  final double width;
  final VoidCallback onTap;

  static const radius = 20.0;

  /// Height of the thumbnail for a card [width] wide (4:3).
  static double thumbnailHeight(double width) => width * .75;

  @override
  Widget build(BuildContext context) {
    final item = link.link;
    final primary = LinkVaultThemeTokens.primary(context);
    final textTheme = Theme.of(context).textTheme;
    final title = item.title.cleanLine.sentenceDisplayText;
    final domain = item.domain.replaceFirst(RegExp(r'^www\.'), '');
    return Semantics(
      button: true,
      selected: picked,
      label: title,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: width,
                height: thumbnailHeight(width),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(radius),
                      child: NetworkCoverImage(
                        url: linkPreviewImageUrl(link),
                        fallback: LinkCoverFallback(
                          domain: item.domain,
                          iconUrl: item.faviconUrl,
                        ),
                      ),
                    ),
                    if (picked) ...[
                      DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(radius),
                          border: Border.all(color: primary, width: 3),
                        ),
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: CircleAvatar(
                          radius: 11,
                          backgroundColor: primary,
                          child: Icon(
                            Icons.check_rounded,
                            size: 15,
                            color: LinkVaultThemeTokens.onPrimary(context),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 8),
              ExcludeSemantics(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall?.copyWith(
                    color: LinkVaultThemeTokens.ink(context),
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                domain,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelMedium?.copyWith(
                  color: LinkVaultThemeTokens.secondaryInk(context),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
