/// An X post's video: the mp4 file to play and its proportions.
class XVideo {
  const XVideo({required this.url, required this.aspectRatio});

  final Uri url;

  /// Width over height.
  final double aspectRatio;
}
