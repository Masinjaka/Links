import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/features/link_details/presentation/widget/link_details_video_card.dart';

Future<Size> _cardSize(
  WidgetTester tester, {
  required double aspectRatio,
  double screenHeight = 800,
}) async {
  tester.view
    ..physicalSize = Size(400, screenHeight)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: ListView(
          children: [
            LinkDetailsVideoCard(
              aspectRatio: aspectRatio,
              child: const SizedBox(),
            ),
          ],
        ),
      ),
    ),
  );
  return tester.getSize(find.byKey(const Key('link-details-video-card')));
}

void main() {
  testWidgets('landscape videos fill the inset width at 16:9', (tester) async {
    final size = await _cardSize(tester, aspectRatio: 16 / 9);
    expect(size.width, 352);
    expect(size.height, closeTo(198, .01));
  });

  testWidgets('upright videos span the inset width on a tall screen', (
    tester,
  ) async {
    final size = await _cardSize(
      tester,
      aspectRatio: 9 / 16,
      screenHeight: 900,
    );
    expect(size.width, 352);
    expect(size.width / size.height, closeTo(9 / 16, .001));
  });

  testWidgets('upright videos are capped by the screen height', (tester) async {
    final size = await _cardSize(tester, aspectRatio: 9 / 16);
    expect(
      size.height,
      closeTo(800 * LinkDetailsVideoCard.maxHeightFactor, .01),
    );
    expect(size.width / size.height, closeTo(9 / 16, .001));
  });

  testWidgets('square videos stay square', (tester) async {
    final size = await _cardSize(tester, aspectRatio: 1);
    expect(size, const Size(352, 352));
  });

  testWidgets('the video is clipped to rounded corners', (tester) async {
    await _cardSize(tester, aspectRatio: 16 / 9);
    final clip = tester.widget<ClipRRect>(find.byType(ClipRRect));
    expect(
      clip.borderRadius,
      BorderRadius.circular(LinkDetailsVideoCard.radius),
    );
  });
}
