import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:linkvault/features/collections/provider/collection_view_provider.dart';
import 'package:linkvault/features/collections/provider/links_view_notifier.dart';

/// How the Links tab shows its links: the focus list until a board is
/// chosen, remembered across launches (apart from the collections' view).
final feedLinksViewProvider =
    NotifierProvider<LinksViewNotifier, CollectionLinksView>(
      () => LinksViewNotifier(
        key: 'feed_view',
        initial: CollectionLinksView.list,
      ),
    );
