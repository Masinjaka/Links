import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/shared/presentation/widgets/focus_list/dominant_color_builder.dart';

void main() {
  testWidgets('no picture means no colour', (tester) async {
    Color? seen = Colors.red;
    for (final url in [null, '', '   ']) {
      await tester.pumpWidget(
        DominantColorBuilder(
          url: url,
          builder: (context, color) {
            seen = color;
            return const SizedBox();
          },
        ),
      );
      expect(seen, isNull);
    }
  });
}
