import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/app/linkvault_text_theme.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_title_row.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_menu_action.dart';

import 'link_details_header_harness.dart';

void main() {
  testWidgets('the title is calm: Nunito Sans 18, weight 600', (tester) async {
    await pumpHeaderPart(tester, (info) => LinkDetailsTitleRow(info: info));

    final field = tester.widget<TextField>(
      find.byKey(const Key('link-details-title-field')),
    );
    expect(field.style?.fontFamily, linkVaultTitleFamily);
    expect(field.style?.fontSize, 18);
    expect(field.style?.fontWeight, FontWeight.w600);
  });

  testWidgets('domain, collection and age sit under the title', (tester) async {
    await pumpHeaderPart(tester, (info) => LinkDetailsTitleRow(info: info));

    expect(find.text('manifesto.io'), findsOneWidget);
    expect(find.text('Fitness'), findsOneWidget);
    expect(find.textContaining('Added'), findsOneWidget);
    final title = tester.getRect(
      find.byKey(const Key('link-details-title-field')),
    );
    final domain = tester.getRect(find.byKey(const Key('link-details-domain')));
    expect(domain.top, greaterThanOrEqualTo(title.bottom));
  });

  testWidgets('the heart beside the title toggles the favourite', (
    tester,
  ) async {
    final calls = await pumpHeaderPart(
      tester,
      (info) => LinkDetailsTitleRow(info: info),
    );

    final heart = find.byKey(const ValueKey('link-details-action-favourite'));
    expect(tester.getRect(heart).right, 412 - 14);
    await tester.tap(heart);

    expect(calls.actions, [LinkMenuAction.favourite]);
  });

  testWidgets('tapping the domain edits the address in its place', (
    tester,
  ) async {
    await pumpHeaderPart(tester, (info) => LinkDetailsTitleRow(info: info));

    await tester.tap(find.byKey(const Key('link-details-domain')));
    await tester.pump();

    expect(find.byKey(const Key('link-details-url-field')), findsOneWidget);
  });
}
