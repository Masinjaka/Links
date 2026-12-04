class AddLinkMetadata {
  const AddLinkMetadata({
    required this.url,
    required this.host,
    required this.title,
    required this.description,
    this.imageUrl,
    this.siteIconUrl,
    this.readingTime,
    this.canonicalUrl,
    this.contentType = 'webpage',
    this.videoUrl,
  });

  final String url;
  final String host;
  final String title;
  final String description;
  final String? imageUrl;
  final String? siteIconUrl;
  final String? readingTime;
  final String? canonicalUrl;
  final String contentType;

  /// Playable or embeddable video advertised by the page (`og:video`).
  final String? videoUrl;
}
