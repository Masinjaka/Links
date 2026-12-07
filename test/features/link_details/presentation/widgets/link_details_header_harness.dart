import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/features/feed/repository/link_entities.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_editor.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_header_info.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_menu_action.dart';
import 'package:linkvault/features/settings/provider/settings_providers.dart';
import 'package:linkvault/l10n/app_localizations.dart';

import '../../../../support/linkvault_test_harness.dart';
import 'memory_preference_store.dart';

/// What the header's actions were asked to do.
class HeaderCalls {
  var opens = 0;
  var options = 0;
  final actions = <LinkMenuAction>[];
}

/// The fixture link at [url] (no picture unless the URL has one).
LinkWithTags headerLink({
  String url = 'https://manifesto.io/kinetic',
  String title = 'FUTURISM MANIFESTO 2024',
  bool favourite = false,
  bool pinned = false,
}) {
  return LinkWithTags(
    link: primaryLink.link.copyWith(
      url: url,
      originalUrl: url,
      title: title,
      isFavourite: favourite,
      isPinned: pinned,
    ),
    preview: null,
    tags: primaryLink.tags,
  );
}

/// Pumps [build] with a header info for [link] on a Pixel 7 Pro sized
/// screen (412 wide), videos not starting by themselves, preferences kept
/// in [preferences].
Future<HeaderCalls> pumpHeaderPart(
  WidgetTester tester,
  Widget Function(LinkDetailsHeaderInfo info) build, {
  LinkWithTags? link,
  Size size = const Size(412, 892),
  MemoryPreferenceStore? preferences,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final shown = link ?? headerLink();
  final calls = HeaderCalls();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appPreferenceStoreProvider.overrideWithValue(
          preferences ?? MemoryPreferenceStore(),
        ),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: Scaffold(
          body: ListView(
            children: [
              Consumer(
                builder: (context, ref, _) => build(
                  LinkDetailsHeaderInfo(
                    link: shown,
                    editor: LinkDetailsEditor(
                      ref: ref,
                      link: shown,
                      collectionId: 1,
                    ),
                    label: Colors.orange,
                    collectionName: 'Fitness',
                    collectionId: 1,
                    onOpen: () => calls.opens++,
                    onAction: calls.actions.add,
                    onOptions: () => calls.options++,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  return calls;
}
