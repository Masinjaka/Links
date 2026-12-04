import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/features/add_link/presentation/widget/add_link_spotlight_card.dart';
import 'package:linkvault/features/add_link/repository/add_link_metadata.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_card_shell.dart';

Widget _card(AsyncValue<AddLinkMetadata?> preview, {Color? accent}) {
  return MaterialApp(
    home: Scaffold(
      body: AddLinkSpotlightCard(
        preview: preview,
        rawUrl: 'https://www.example.com/a',
        accent: accent,
      ),
    ),
  );
}

FocusCardShell _shell(WidgetTester tester) =>
    tester.widget<FocusCardShell>(find.byType(FocusCardShell));

void main() {
  testWidgets('while loading it is titled with the domain', (tester) async {
    await tester.pumpWidget(_card(const AsyncLoading()));

    expect(_shell(tester).title, 'example.com');
    expect(find.text('Fetching details…'), findsOneWidget);
    expect(find.byKey(const Key('add-link-metadata-shimmer')), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const Key('add-link-metadata-card'))).height,
      AddLinkSpotlightCard.height,
    );
  });

  testWidgets('loaded details read like the list card', (tester) async {
    await tester.pumpWidget(
      _card(
        const AsyncData(
          AddLinkMetadata(
            url: 'https://example.com/a',
            host: 'example.com',
            title: 'KINETIC FUTURISM',
            description: 'A reference for motion.',
          ),
        ),
        accent: Colors.purple,
      ),
    );

    expect(find.text('Kinetic futurism'), findsOneWidget);
    expect(find.text('A reference for motion.'), findsOneWidget);
    final shell = _shell(tester);
    expect(shell.state.focus, 1);
    expect(shell.state.accent, Colors.purple);
  });

  testWidgets('missing details are said plainly', (tester) async {
    await tester.pumpWidget(_card(const AsyncData(null)));

    expect(_shell(tester).title, 'example.com');
    expect(find.text('Metadata unavailable'), findsOneWidget);
  });
}
