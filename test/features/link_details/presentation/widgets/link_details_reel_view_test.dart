import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/features/link_details/presentation/widget/link_details_action_chips.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_header.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_hero_media.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_reel_layout.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_video_card.dart';
import 'package:linkvault/features/link_details/provider/reel_view_notifier.dart';

import 'link_details_header_harness.dart';
import 'memory_preference_store.dart';

const _reel = 'https://www.facebook.com/reel/1234567890';
const _size = Key('link-details-video-size');
const _card = Key('link-details-video-card');

Future<void> _pumpReel(
  WidgetTester tester, [
  MemoryPreferenceStore? preferences,
]) async {
  await pumpHeaderPart(
    tester,
    (info) => LinkDetailsHeader(info: info),
    link: headerLink(url: _reel),
    preferences: preferences,
  );
  await tester.pump();
}

void main() {
  testWidgets('reels open beside the title, with a button for a larger view', (
    tester,
  ) async {
    await _pumpReel(tester);

    expect(find.byType(LinkDetailsReelLayout), findsOneWidget);
    expect(find.byTooltip('Larger video'), findsOneWidget);
    final card = tester.getRect(find.byKey(_card));
    final button = tester.getRect(find.byKey(_size));
    expect(button.top, card.top + 8);
    expect(button.right, card.right - 8);
  });

  testWidgets('the larger view puts the video above, with less side padding', (
    tester,
  ) async {
    await _pumpReel(tester);
    final player = tester.state(find.byType(LinkDetailsHeroMedia));

    await tester.tap(find.byKey(_size));
    await tester.pump();

    expect(find.byType(LinkDetailsReelLayout), findsNothing);
    expect(find.byType(LinkDetailsActionChips), findsOneWidget);
    final card = tester.getRect(find.byKey(_card));
    // As wide as 12 px sides allow, unless the screen height caps it first.
    final capped = 892 * LinkDetailsVideoCard.maxHeightFactor * 9 / 16;
    expect(card.width, closeTo(capped < 388 ? capped : 388, .01));
    expect(card.center.dx, 206);
    final title = tester.getRect(
      find.byKey(const Key('link-details-title-field')),
    );
    expect(title.top, greaterThan(card.bottom));
    expect(find.byTooltip('Smaller video'), findsOneWidget);
    // The same player moved, so the video keeps playing.
    expect(tester.state(find.byType(LinkDetailsHeroMedia)), same(player));
  });

  testWidgets('Smaller video goes back beside the title', (tester) async {
    await _pumpReel(tester);

    await tester.tap(find.byKey(_size));
    await tester.pump();
    await tester.tap(find.byKey(_size));
    await tester.pump();

    expect(find.byType(LinkDetailsReelLayout), findsOneWidget);
  });

  testWidgets('the chosen view is remembered', (tester) async {
    final preferences = MemoryPreferenceStore();
    await _pumpReel(tester, preferences);

    await tester.tap(find.byKey(_size));
    await tester.pump();

    expect(preferences.values[ReelViewNotifier.key], 'large');
  });

  testWidgets('a stored large view opens large', (tester) async {
    await _pumpReel(
      tester,
      MemoryPreferenceStore({ReelViewNotifier.key: 'large'}),
    );

    expect(find.byType(LinkDetailsReelLayout), findsNothing);
    expect(find.byTooltip('Smaller video'), findsOneWidget);
  });

  testWidgets('wide videos have no size button', (tester) async {
    await pumpHeaderPart(
      tester,
      (info) => LinkDetailsHeader(info: info),
      link: headerLink(url: 'https://example.com/clip.mp4'),
    );

    expect(find.byKey(_size), findsNothing);
  });
}
