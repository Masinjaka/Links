import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:linkvault/features/settings/provider/settings_providers.dart';

/// How a collection shows its links: a two-column [board] of pictures, or
/// the same focus [list] as the Links tab.
enum CollectionLinksView { board, list }

/// The view last chosen in any collection, remembered across launches.
final collectionLinksViewProvider =
    NotifierProvider<CollectionLinksViewNotifier, CollectionLinksView>(
      CollectionLinksViewNotifier.new,
    );

class CollectionLinksViewNotifier extends Notifier<CollectionLinksView> {
  static const _key = 'collection_view';
  var _selectedLocally = false;

  @override
  CollectionLinksView build() {
    unawaited(_restore());
    return CollectionLinksView.board;
  }

  void select(CollectionLinksView value) {
    if (value == state) return;
    _selectedLocally = true;
    state = value;
    unawaited(
      ref.read(appPreferenceStoreProvider).writeString(_key, value.name),
    );
  }

  Future<void> _restore() async {
    final stored = await ref.read(appPreferenceStoreProvider).readString(_key);
    if (_selectedLocally || stored == null) return;
    for (final value in CollectionLinksView.values) {
      if (value.name == stored) state = value;
    }
  }
}
