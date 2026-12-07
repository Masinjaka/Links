import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:linkvault/features/collections/provider/collection_view_provider.dart';
import 'package:linkvault/features/settings/provider/settings_providers.dart';

/// The links view chosen on one page, stored under [key] so it is
/// remembered across launches; [initial] until one has been chosen.
class LinksViewNotifier extends Notifier<CollectionLinksView> {
  LinksViewNotifier({required this.key, required this.initial});

  final String key;
  final CollectionLinksView initial;
  var _selectedLocally = false;

  @override
  CollectionLinksView build() {
    unawaited(_restore());
    return initial;
  }

  void select(CollectionLinksView value) {
    if (value == state) return;
    _selectedLocally = true;
    state = value;
    unawaited(
      ref.read(appPreferenceStoreProvider).writeString(key, value.name),
    );
  }

  Future<void> _restore() async {
    final stored = await ref.read(appPreferenceStoreProvider).readString(key);
    if (_selectedLocally || stored == null) return;
    for (final value in CollectionLinksView.values) {
      if (value.name == stored) state = value;
    }
  }
}
