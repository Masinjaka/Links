import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:linkvault/features/collections/provider/links_view_notifier.dart';

/// How links are shown: a two-column [board] of pictures, or the focus
/// [list] of the Links tab.
enum CollectionLinksView { board, list }

/// The view last chosen in any collection, remembered across launches.
final collectionLinksViewProvider =
    NotifierProvider<LinksViewNotifier, CollectionLinksView>(
      () => LinksViewNotifier(
        key: 'collection_view',
        initial: CollectionLinksView.board,
      ),
    );

/// How the Collections tab shows collections: a two-column [board] grid,
/// or the focus [list]. Remembered across launches.
final collectionsPageViewProvider =
    NotifierProvider<LinksViewNotifier, CollectionLinksView>(
      () => LinksViewNotifier(
        key: 'collections_page_view',
        initial: CollectionLinksView.list,
      ),
    );
