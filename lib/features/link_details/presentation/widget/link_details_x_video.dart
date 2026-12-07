import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:linkvault/features/link_details/provider/x_video_provider.dart';
import 'package:linkvault/shared/presentation/widgets/video/file_video_view.dart';

/// Plays an X post's video: its file is looked up first ([placeholder]
/// meanwhile), then plays like any media file. [onError] when the post
/// has no video or it can't be reached.
class LinkDetailsXVideo extends ConsumerWidget {
  const LinkDetailsXVideo({
    super.key,
    required this.postId,
    required this.muted,
    required this.placeholder,
    required this.onError,
  });

  final String postId;
  final bool muted;
  final Widget placeholder;
  final VoidCallback onError;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final video = ref.watch(xVideoProvider(postId));
    final found = video.value;
    if (found != null) {
      return FileVideoView(
        url: found.url,
        muted: muted,
        placeholder: placeholder,
        onError: onError,
      );
    }
    if (!video.isLoading) {
      // Not while building: the parent swaps this out for its picture.
      WidgetsBinding.instance.addPostFrameCallback((_) => onError());
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        placeholder,
        const Center(
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}
