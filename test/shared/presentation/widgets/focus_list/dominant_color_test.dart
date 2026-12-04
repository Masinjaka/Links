import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/shared/presentation/widgets/focus_list/dominant_color_cache.dart';

List<int> pixels(List<(Color, int)> runs) => [
  for (final (color, count) in runs)
    for (var i = 0; i < count; i++) ...[
      (color.r * 255).round(),
      (color.g * 255).round(),
      (color.b * 255).round(),
      255,
    ],
];

void main() {
  test('a vivid subject wins over a larger plain background', () {
    const teal = Color(0xFF1E7F86);
    final color = dominantColorOf(
      pixels([(const Color(0xFFFFFFFF), 220), (teal, 180)]),
    );
    expect(color, isNotNull);
    expect(color!.b, greaterThan(color.r));
  });

  test('black-and-white pictures have no colour', () {
    final color = dominantColorOf(
      pixels([(const Color(0xFF000000), 300), (const Color(0xFFF5F5F5), 100)]),
    );
    expect(color, isNull);
  });

  test('transparent and empty images have no colour', () {
    expect(dominantColorOf(const []), isNull);
    expect(dominantColorOf(const [10, 20, 30, 0]), isNull);
  });
}
