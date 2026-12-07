import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:linkvault/features/link_details/provider/reel_view_notifier.dart';

/// Where an upright video sits in the details sheet: beside the title and
/// actions, or large above them.
enum ReelView { sideBySide, large }

/// The reel view chosen last, for every sheet (see [ReelViewNotifier]).
final reelViewProvider = NotifierProvider<ReelViewNotifier, ReelView>(
  ReelViewNotifier.new,
);
