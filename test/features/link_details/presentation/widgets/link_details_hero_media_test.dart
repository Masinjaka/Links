import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/core/video/video_source.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_hero_media.dart';
import 'package:linkvault/l10n/app_localizations.dart';
import 'package:linkvault/shared/presentation/widgets/video/file_video_view.dart';

const _picture = ColoredBox(key: Key('hero-picture'), color: Colors.teal);
final _file = VideoSource.parse('https://example.com/clip.mp4');

Future<void> _pump(
  WidgetTester tester, {
  required VideoSource? video,
  bool reducedMotion = false,
  VoidCallback? onOpenExternally,
}) {
  return tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reducedMotion),
        child: Scaffold(
          body: SizedBox(
            height: 220,
            child: LinkDetailsHeroMedia(
              picture: _picture,
              video: video,
              onOpenExternally: onOpenExternally ?? () {},
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('a link without a video shows only its picture', (tester) async {
    await _pump(tester, video: null);

    expect(find.byKey(const Key('hero-picture')), findsOneWidget);
    expect(find.byKey(const Key('link-details-play')), findsNothing);
    expect(find.byType(FileVideoView), findsNothing);
  });

  testWidgets('a video starts by itself, muted, once the page is open', (
    tester,
  ) async {
    await _pump(tester, video: _file);

    final player = tester.widget<FileVideoView>(find.byType(FileVideoView));
    expect(player.muted, isTrue);
    expect(find.byKey(const Key('link-details-play')), findsNothing);
  });

  testWidgets('reduced motion waits for play and then plays with sound', (
    tester,
  ) async {
    await _pump(tester, video: _file, reducedMotion: true);

    expect(find.byType(FileVideoView), findsNothing);
    expect(find.byKey(const Key('link-details-play')), findsOneWidget);

    await tester.tap(find.byKey(const Key('link-details-play')));
    await tester.pump();
    final player = tester.widget<FileVideoView>(find.byType(FileVideoView));
    expect(player.muted, isFalse);
  });

  testWidgets('a file that cannot play here opens the page instead', (
    tester,
  ) async {
    var opened = 0;
    await _pump(tester, video: _file, onOpenExternally: () => opened++);
    // The test host has no video player, so the file fails to load.
    await tester.pumpAndSettle();

    expect(find.byType(FileVideoView), findsNothing);
    expect(find.byKey(const Key('hero-picture')), findsOneWidget);
    await tester.tap(find.byKey(const Key('link-details-play')));
    expect(opened, 1);
  });
}
