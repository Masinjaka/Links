import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import 'package:linkvault/l10n/linkvault_localizations.dart';
import 'package:linkvault/shared/presentation/widgets/overlay_circle_button.dart';

/// Plays a direct media file (mp4, webm, HLS…) inline with minimal
/// controls: tap to pause or resume, scrub along the bottom bar. [muted]
/// starts it silent and looping (autoplay), with a button to turn the
/// sound on.
class FileVideoView extends StatefulWidget {
  const FileVideoView({
    super.key,
    required this.url,
    required this.onError,
    this.muted = false,
    this.placeholder,
  });

  final Uri url;

  /// Called when the file cannot be played here (codec, network…).
  final VoidCallback onError;
  final bool muted;

  /// Shown until the first frame is ready (a spinner on black otherwise).
  final Widget? placeholder;

  @override
  State<FileVideoView> createState() => _FileVideoViewState();
}

class _FileVideoViewState extends State<FileVideoView> {
  late final VideoPlayerController _controller =
      VideoPlayerController.networkUrl(
        widget.url,
        videoPlayerOptions: VideoPlayerOptions(mixWithOthers: widget.muted),
      );
  late var _muted = widget.muted;

  @override
  void initState() {
    super.initState();
    _controller
        .initialize()
        .then((_) async {
          if (!mounted) return;
          if (_muted) {
            await _controller.setVolume(0);
            await _controller.setLooping(true);
          }
          if (!mounted) return;
          setState(() {});
          await _controller.play();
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

  void _toggleSound() {
    setState(() => _muted = !_muted);
    _controller.setVolume(_muted ? 0 : 1);
  }

  @override
  Widget build(BuildContext context) {
    final value = _controller.value;
    if (!value.isInitialized) {
      return widget.placeholder ??
          const ColoredBox(
            color: Colors.black,
            child: Center(
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: Colors.white,
              ),
            ),
          );
    }
    final text = linkVaultLocalizationsOf(context);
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
            if (widget.muted)
              Positioned(
                right: 12,
                bottom: 14,
                child: OverlayCircleButton(
                  key: const Key('video-sound-toggle'),
                  icon: _muted
                      ? Icons.volume_off_rounded
                      : Icons.volume_up_rounded,
                  tooltip: _muted ? text.videoSoundOn : text.videoSoundOff,
                  size: 32,
                  onPressed: _toggleSound,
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
