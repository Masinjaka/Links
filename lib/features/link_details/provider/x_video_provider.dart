import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:linkvault/core/video/x_video.dart';
import 'package:linkvault/core/video/x_video_resolver.dart';
import 'package:linkvault/features/add_link/provider/add_link_metadata_providers.dart';

/// The video of the X post with this id (null when it has none), looked
/// up when the details sheet plays it.
final xVideoProvider = FutureProvider.autoDispose.family<XVideo?, String>(
  (ref, postId) =>
      XVideoResolver(ref.watch(addLinkDioProvider)).resolve(postId),
);
