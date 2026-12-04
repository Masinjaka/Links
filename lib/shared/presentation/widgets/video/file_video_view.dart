import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

/// Plays a direct media file (mp4, webm, HLS…) inline with minimal
/// controls: tap to pause or resume, scrub along the bottom bar.
class FileVideoView extends StatefulWidget {
  const FileVideoView({super.key, required this.url, required this.onError});

  final Uri url;

  /// Called when the file cannot be played here (codec, network…).
  final VoidCallback onError;

  @override
  State<FileVideoView> createState() => _FileVideoViewState();
}

class _FileVideoViewState extends State<FileVideoView> {
  late final VideoPlayerController _controller =
      VideoPlayerController.networkUrl(widget.url);

  @override
  void initState() {
    super.initState();
    _controller
        .initialize()
        .then((_) {
          if (!mounted) return;
          setState(() {});
          _controller.play();
        })
        .catchError((Object _) {
          if (mounted) widget.onError();
        });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    _controller.value.isPlaying ? _controller.pause() : _controller.play();
  }

  @override
  Widget build(BuildContext context) {
    final value = _controller.value;
    if (!value.isInitialized) {
      return const ColoredBox(
        color: Colors.black,
        child: Center(
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: Colors.white,
          ),
        ),
      );
    }
    return ColoredBox(
      color: Colors.black,
      child: GestureDetector(
        onTap: _toggle,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Center(
              child: AspectRatio(
                aspectRatio: value.aspectRatio,
                child: VideoPlayer(_controller),
              ),
            ),
            ValueListenableBuilder<VideoPlayerValue>(
              valueListenable: _controller,
              builder: (context, value, _) => AnimatedOpacity(
                opacity: value.isPlaying ? 0 : 1,
                duration: const Duration(milliseconds: 150),
                child: const Center(
                  child: Icon(
                    Icons.play_circle_fill_rounded,
                    size: 56,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: VideoProgressIndicator(
                _controller,
                allowScrubbing: true,
                padding: const EdgeInsets.only(top: 12),
                colors: VideoProgressColors(
                  playedColor: Theme.of(context).colorScheme.primary,
                  bufferedColor: Colors.white38,
                  backgroundColor: Colors.white12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
