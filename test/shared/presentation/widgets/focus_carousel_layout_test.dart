import 'package:flutter_test/flutter_test.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_carousel_layout.dart';

void main() {
  const layout = FocusCarouselLayout(height: 680, obscuredBottom: 90);

  test('slots fill the carousel exactly', () {
    expect(layout.weights.reduce((a, b) => a + b), closeTo(680, 2));
  });

  test('the focused slot is the largest and centred above the nav bar', () {
    final weights = layout.weights;
    final focus = weights.reduce((a, b) => a > b ? a : b);
    final index = weights.indexOf(focus);
    final above = weights.take(index).fold<int>(0, (sum, w) => sum + w);
    final centre = above + focus / 2;
    expect(centre, closeTo((680 - 90) / 2, 2));
  });

  test('pills get smaller further from the focused slot', () {
    final weights = layout.weights;
    final index = weights.indexOf(weights.reduce((a, b) => a > b ? a : b));
    final below = weights.sublist(index + 1);
    final above = weights.sublist(0, index).reversed.toList();
    for (final side in [above, below]) {
      expect(side.first, closeTo(60, 1));
      for (var i = 1; i < side.length - 1; i++) {
        expect(side[i], lessThanOrEqualTo(side[i - 1]));
        expect(side[i], greaterThanOrEqualTo(FocusCarouselLayout.minPill - 1));
      }
    }
  });

  test('focus maps slot extents to 0..1 and shrink only below pill size', () {
    expect(layout.focusOf(layout.focus), 1);
    expect(layout.focusOf(60), 0);
    expect(layout.focusOf(30), 0);
    expect(layout.shrinkOf(60), 0);
    expect(layout.shrinkOf(30), closeTo(.5, .01));
  });

  test('short screens keep a usable focused card', () {
    const small = FocusCarouselLayout(height: 360, obscuredBottom: 90);
    expect(small.focus, greaterThanOrEqualTo(240));
    expect(small.weights.reduce((a, b) => a + b), closeTo(360, 2));
  });
}
