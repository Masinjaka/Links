import 'package:linkvault/features/add_link/domain/normalized_url.dart';

/// Site name shown for a typed address: its domain without "www.", or the
/// text itself when it isn't a usable address.
String linkHostOf(String rawUrl) {
  try {
    final domain = const UrlNormalizer().normalize(rawUrl).domain;
    return domain.replaceFirst(RegExp(r'^www\.'), '');
  } on FormatException {
    return rawUrl.trim();
  }
}
