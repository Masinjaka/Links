import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/features/link_details/presentation/widget/link_details_action_chips.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_action_list.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_header.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_reel_layout.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_stacked_header.dart';

import 'link_details_header_harness.dart';

const _reel = 'https://www.facebook.com/reel/1234567890';
const _wide = 'https://example.com/clip.mp4';

Rect _rect(WidgetTester tester, Finder finder) => tester.getRect(finder);

void main() {
  testWidgets('upright videos sit beside the title and a list of actions', (
    tester,
  ) async {
    await pumpHeaderPart(
      tester,
      (info) => LinkDetailsHeader(info: info),
      link: headerLink(url: _reel, title: 'Core'),
    );

    expect(find.byType(LinkDetailsReelLayout), findsOneWidget);
    expect(find.byType(LinkDetailsActionList), findsOneWidget);
    expect(find.byType(LinkDetailsActionChips), findsNothing);
    final video = _rect(
      tester,
      find.byKey(const Key('link-details-video-card')),
    );
    expect(video.left, 16);
    expect(video.top, 24);
    expect(video.width, 200);
    expect(video.height, closeTo(200 * 16 / 9, .01));
    final title = _rect(
      tester,
      find.byKey(const Key('link-details-title-field')),
    );
    expect(title.left, video.right + 16);
    // A short title leaves the list level with the video's bottom edge.
    final list = _rect(tester, find.byType(LinkDetailsActionList));
    expect(list.bottom, closeTo(video.bottom, .01));
  });

  testWidgets('a long title in the reel column lets the row grow', (
    tester,
  ) async {
    await pumpHeaderPart(
      tester,
      (info) => LinkDetailsHeader(info: info),
      link: headerLink(
        url: _reel,
        title:
            'A very long reel title that keeps going well past two lines '
            'in the narrow column beside the video',
      ),
    );

    final video = _rect(
      tester,
      find.byKey(const Key('link-details-video-card')),
    );
    final list = _rect(tester, find.byType(LinkDetailsActionList));
    expect(list.bottom, greaterThanOrEqualTo(video.bottom));
    expect(tester.takeException(), isNull);
  });

  testWidgets('wide videos stack the title and the action row under them', (
    tester,
  ) async {
    await pumpHeaderPart(
      tester,
      (info) => LinkDetailsHeader(info: info),
      link: headerLink(url: _wide),
    );

    expect(find.byType(LinkDetailsStackedHeader), findsOneWidget);
    expect(find.byType(LinkDetailsActionChips), findsOneWidget);
    expect(find.byType(LinkDetailsActionList), findsNothing);
    final video = _rect(
      tester,
      find.byKey(const Key('link-details-video-card')),
    );
    expect(video.left, 24);
    expect(video.width, 364);
    expect(video.height, closeTo(364 * 9 / 16, .01));
    final title = _rect(
      tester,
      find.byKey(const Key('link-details-title-field')),
    );
    expect(title.top, greaterThan(video.bottom));
  });

  testWidgets('a page without picture or video opens on a short band', (
    tester,
  ) async {
    await pumpHeaderPart(tester, (info) => LinkDetailsHeader(info: info));

    expect(find.byKey(const Key('link-details-video-card')), findsNothing);
    expect(find.byType(LinkDetailsActionChips), findsOneWidget);
    final title = _rect(
      tester,
      find.byKey(const Key('link-details-title-field')),
    );
    expect(title.top, LinkDetailsHeader.bandHeight + 12);
  });

  testWidgets('the full page adds a back button', (tester) async {
    var back = 0;
    await pumpHeaderPart(
      tester,
      (info) => LinkDetailsHeader(info: info, onBack: () => back++),
    );

    await tester.tap(find.byKey(const Key('link-details-close')));
    expect(back, 1);
  });
}
