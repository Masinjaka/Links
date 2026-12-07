import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/core/text/stored_text.dart';
import 'package:linkvault/core/video/video_source.dart';
import 'package:linkvault/features/feed/presentation/widgets/feed_selection_checkbox.dart';
import 'package:linkvault/features/feed/presentation/widgets/link_card_display_formatters.dart';
import 'package:linkvault/features/feed/presentation/widgets/link_cover_fallback.dart';
import 'package:linkvault/features/feed/repository/link_entities.dart';
import 'package:linkvault/shared/presentation/widgets/network_cover_image.dart';

/// One page on a collection's board: its picture (or the site's initial),
/// favourite, pin and video marks on it, then the headline (two lines at
/// most) and the site with its reading time.
class CollectionBoardTile extends StatelessWidget {
  const CollectionBoardTile({
    super.key,
    required this.link,
    required this.pictureHeight,
    required this.onTap,
    required this.onLongPress,
    this.selectionMode = false,
    this.selected = false,
  });

  final LinkWithTags link;
  final double pictureHeight;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final bool selectionMode;
  final bool selected;

  static const _radius = 16.0;
  static final _minutes = RegExp(r'\d+');

  @override
  Widget build(BuildContext context) {
    final item = link.link;
    final textTheme = Theme.of(context).textTheme;
    final minutes = _minutes.firstMatch(item.readingTime)?.group(0);
    final site = item.domain.replaceFirst(RegExp(r'^www\.'), '');
    return Semantics(
      button: true,
      selected: selectionMode && selected,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(_radius),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _picture(context),
            const SizedBox(height: 7),
            Text(
              item.title.cleanLine,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: textTheme.titleSmall?.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                height: 1.25,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              minutes == null ? site : '$site · $minutes min',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodySmall?.copyWith(
                fontSize: 12,
                color: LinkVaultThemeTokens.secondaryInk(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _picture(BuildContext context) {
    final item = link.link;
    final video = VideoSource.resolve(
      item.url,
      advertised: link.preview?.videoUrl,
      canonical: item.canonicalUrl,
      picture: linkPreviewImageUrl(link),
    );
    final accent = LinkVaultThemeTokens.primary(context);
    return Container(
      height: pictureHeight,
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(_radius),
        border: selectionMode && selected
            ? Border.all(color: accent, width: 3)
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_radius),
        child: Stack(
          fit: StackFit.expand,
          children: [
            NetworkCoverImage(
              url: linkPreviewImageUrl(link),
              fallback: LinkCoverFallback(
                domain: item.domain,
                iconUrl: item.faviconUrl,
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: Row(
                children: [
                  if (item.isPinned) _badge(Icons.push_pin_rounded),
                  if (item.isFavourite)
                    _badge(Icons.favorite_rounded, color: accent),
                ],
              ),
            ),
            if (video != null)
              Positioned(
                left: 8,
                bottom: 8,
                child: _badge(Icons.play_arrow_rounded),
              ),
            if (selectionMode)
              Positioned(
                top: 8,
                left: 8,
                child: FeedSelectionCheckbox(selected: selected),
              ),
          ],
        ),
      ),
    );
  }

  Widget _badge(IconData icon, {Color color = Colors.white}) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: .45),
          shape: BoxShape.circle,
        ),
        child: SizedBox.square(
          dimension: 26,
          child: Icon(icon, size: 15, color: color),
        ),
      ),
    );
  }
}
