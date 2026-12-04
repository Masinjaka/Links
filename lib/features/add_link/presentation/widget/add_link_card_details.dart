import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/core/text/stored_text.dart';
import 'package:linkvault/features/add_link/presentation/widget/add_link_widgets.dart';
import 'package:linkvault/features/add_link/repository/add_link_metadata.dart';
import 'package:linkvault/l10n/linkvault_localizations.dart';

/// Lines under the title of the link being added, as in the list: the
/// site, then its description. While details load it says so over a
/// shimmer; when they can't be fetched it says that instead.
class AddLinkCardDetails extends StatelessWidget {
  const AddLinkCardDetails({
    super.key,
    required this.preview,
    required this.host,
  });

  final AsyncValue<AddLinkMetadata?> preview;
  final String host;

  @override
  Widget build(BuildContext context) {
    final strings = linkVaultLocalizationsOf(context);
    final textTheme = Theme.of(context).textTheme;
    final secondary = LinkVaultThemeTokens.secondaryInk(context);
    final site = Text(
      host,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: textTheme.labelMedium?.copyWith(color: secondary),
    );
    final lineStyle = textTheme.bodySmall?.copyWith(
      color: secondary,
      height: 1.3,
    );
    if (preview case AsyncLoading()) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(strings.metadataFetching, style: lineStyle),
          const SizedBox(height: 10),
          _shimmer(context),
        ],
      );
    }
    final metadata = preview.asData?.value;
    final description = metadata?.description.cleanParagraph ?? '';
    final line = metadata == null ? strings.metadataUnavailable : description;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        site,
        if (line.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            line,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: lineStyle,
          ),
        ],
      ],
    );
  }

  Widget _shimmer(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      key: const Key('add-link-metadata-shimmer'),
      baseColor: onSurface.withValues(alpha: dark ? .14 : .10),
      highlightColor: onSurface.withValues(alpha: dark ? .30 : .04),
      child: const FractionallySizedBox(
        widthFactor: .7,
        child: SkeletonBar(widthFactor: 1),
      ),
    );
  }
}
