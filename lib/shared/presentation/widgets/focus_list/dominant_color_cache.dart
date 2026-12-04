import 'dart:async';
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/painting.dart';

/// Dominant colours of cover images, computed once per address from a tiny
/// (20×20) decode and kept in a small in-memory cache.
class DominantColorCache {
  DominantColorCache._();

  static const _size = 20;
  static const _capacity = 120;
  static final _colors = <String, Color?>{};
  static final _pending = <String, Future<Color?>>{};

  /// Whether [url] has been resolved (its colour may still be null).
  static bool has(String url) => _colors.containsKey(url);

  /// The colour if already known; null while unknown or for no picture.
  static Color? peek(String? url) => url == null ? null : _colors[url];

  /// Resolves the colour of [url] (cached; one decode per address).
  static Future<Color?> resolve(String url) {
    if (_colors.containsKey(url)) return Future.value(_colors[url]);
    return _pending[url] ??= _extract(url).then((color) {
      _pending.remove(url);
      if (_colors.length >= _capacity) _colors.remove(_colors.keys.first);
      return _colors[url] = color;
    });
  }

  static Future<Color?> _extract(String url) async {
    ui.Image? image;
    try {
      image = await _load(
        ResizeImage(
          CachedNetworkImageProvider(url),
          width: _size,
          height: _size,
        ),
      );
      final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      return bytes == null ? null : dominantColorOf(bytes.buffer.asUint8List());
    } catch (_) {
      return null;
    } finally {
      image?.dispose();
    }
  }

  static Future<ui.Image> _load(ImageProvider provider) {
    final stream = provider.resolve(ImageConfiguration.empty);
    final done = Completer<ui.Image>();
    late final ImageStreamListener listener;
    listener = ImageStreamListener(
      (info, _) {
        stream.removeListener(listener);
        if (!done.isCompleted) done.complete(info.image.clone());
        info.dispose();
      },
      onError: (error, _) {
        stream.removeListener(listener);
        if (!done.isCompleted) done.completeError(error);
      },
    );
    stream.addListener(listener);
    return done.future;
  }
}

/// Most representative colour of RGBA pixels: colours are grouped into
/// coarse buckets weighted by how vivid they are, so a large plain
/// background doesn't win over the subject. Near-black, near-white and grey
/// pixels are ignored; a picture without real colour has none (null), and
/// the card keeps the theme's look.
Color? dominantColorOf(List<int> rgba) {
  final weights = <int, double>{};
  final sums = <int, List<int>>{};
  for (var i = 0; i + 3 < rgba.length; i += 4) {
    if (rgba[i + 3] < 128) continue;
    final r = rgba[i], g = rgba[i + 1], b = rgba[i + 2];
    final hsv = HSVColor.fromColor(Color.fromARGB(255, r, g, b));
    if (hsv.value < .18 || hsv.saturation < .18) continue;
    final key = (r >> 5) << 6 | (g >> 5) << 3 | (b >> 5);
    weights[key] = (weights[key] ?? 0) + hsv.saturation * hsv.value;
    final sum = sums[key] ??= [0, 0, 0, 0];
    sum[0] += r;
    sum[1] += g;
    sum[2] += b;
    sum[3]++;
  }
  if (weights.isEmpty) return null;
  final best = weights.entries.reduce((a, b) => a.value >= b.value ? a : b);
  // A few stray coloured pixels in a black-and-white picture don't count.
  if (sums[best.key]![3] * 4 * 40 < rgba.length) return null;
  final sum = sums[best.key]!;
  final n = sum[3];
  final color = Color.fromARGB(255, sum[0] ~/ n, sum[1] ~/ n, sum[2] ~/ n);
  // Keep shades readable behind ink text: mid lightness, never muddy.
  final hsl = HSLColor.fromColor(color);
  return hsl
      .withLightness(hsl.lightness.clamp(.42, .62))
      .withSaturation(hsl.saturation.clamp(.35, .85))
      .toColor();
}
