import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:linkvault/features/link_details/provider/reel_view_provider.dart';
import 'package:linkvault/features/settings/provider/settings_providers.dart';

/// How upright videos open in the details sheet, stored so it is remembered
/// across launches: beside the title until the large view is chosen.
class ReelViewNotifier extends Notifier<ReelView> {
  static const key = 'link_details_reel_view';
  var _selectedLocally = false;

  @override
  ReelView build() {
    unawaited(_restore());
    return ReelView.sideBySide;
  }

  /// Switches between beside the title and large above it.
  void toggle() {
    _selectedLocally = true;
    state = state == ReelView.large ? ReelView.sideBySide : ReelView.large;
    unawaited(
      ref.read(appPreferenceStoreProvider).writeString(key, state.name),
    );
  }

  Future<void> _restore() async {
    final stored = await ref.read(appPreferenceStoreProvider).readString(key);
    if (_selectedLocally || stored == null) return;
    for (final value in ReelView.values) {
      if (value.name == stored) state = value;
    }
  }
}
