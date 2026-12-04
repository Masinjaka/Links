import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/features/add_link/presentation/widget/add_link_body.dart';
import 'package:linkvault/features/add_link/presentation/widget/add_link_save_button.dart';
import 'package:linkvault/features/add_link/repository/add_link_metadata.dart';
import 'package:linkvault/shared/presentation/widgets/compact_pill_button.dart';

void main() {
  final controllers = <TextEditingController>[];

  TextEditingController controller() {
    final value = TextEditingController();
    controllers.add(value);
    return value;
  }

  setUp(() {
    // Tall enough for the whole sheet (its list builds lazily).
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(800, 1400);
    view.devicePixelRatio = 1;
  });

  tearDown(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher.views.first
        .resetPhysicalSize();
    for (final value in controllers) {
      value.dispose();
    }
    controllers.clear();
  });

  Widget body({
    String urlDraft = '',
    AsyncValue<AddLinkMetadata?> preview = const AsyncLoading(),
    TextEditingController? note,
  }) => MaterialApp(
    home: AddLinkBody(
      isEditing: false,
      isSaving: false,
      urlController: controller()..text = urlDraft,
      tagController: controller(),
      noteController: note ?? controller(),
      urlDraft: urlDraft,
      preview: preview,
      availableTags: const [],
      selectedTags: const {},
      collections: const [],
      selectedCollectionId: null,
      onBack: () {},
      onUrlChanged: (_) {},
      onAddTag: (_) {},
      onToggleTag: (_) {},
      onCollectionSelected: (_) {},
      onSave: () {},
    ),
  );

  testWidgets('without a link the sheet only asks for one', (tester) async {
    await tester.pumpWidget(body());

    expect(find.text('NEW LINK'), findsOneWidget);
    expect(find.byKey(const Key('add-link-paste-card')), findsOneWidget);
    expect(find.text('Paste or type a link'), findsOneWidget);
    expect(find.byKey(const Key('add-link-collection-selector')), findsNothing);
    expect(find.byKey(const Key('add-link-note-button')), findsNothing);
    // Nothing to save yet.
    final save = tester.widget<CompactPillButton>(
      find.byType(CompactPillButton).last,
    );
    expect(save.label, 'Add link');
    expect(save.onPressed, isNull);
  });

  testWidgets('a link becomes the card, with its extras under it', (
    tester,
  ) async {
    await tester.pumpWidget(
      body(
        urlDraft: 'https://example.com/a',
        preview: const AsyncData(
          AddLinkMetadata(
            url: 'https://example.com/a',
            host: 'example.com',
            title: 'Kinetic Futurism',
            description: 'A reference.',
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('add-link-paste-card')), findsNothing);
    expect(find.byKey(const Key('add-link-metadata-card')), findsOneWidget);
    expect(find.text('Kinetic futurism'), findsOneWidget);
    expect(find.byKey(const ValueKey('add-link-domain-chip')), findsOneWidget);
    expect(find.text('No collection'), findsOneWidget);
    expect(find.text('Add tags'), findsOneWidget);
    expect(find.text('Add note'), findsOneWidget);
    // Full width of the sheet, inside its 24px margins.
    expect(tester.getSize(find.byType(AddLinkSaveButton)).width, 800 - 48);
    final save = tester.widget<CompactPillButton>(
      find.byType(CompactPillButton).last,
    );
    expect(save.onPressed, isNotNull);
    expect(save.icon, Icons.check_rounded);
  });

  testWidgets('the note pill opens a focused note field', (tester) async {
    // Loaded (no shimmer running), so the sheet can settle.
    await tester.pumpWidget(
      body(urlDraft: 'example.com', preview: const AsyncData(null)),
    );
    expect(find.byKey(const Key('add-link-note-field')), findsNothing);

    await tester.tap(find.byKey(const Key('add-link-note-button')));
    await tester.pumpAndSettle();

    final finder = find.byKey(const Key('add-link-note-field'));
    final note = tester.widget<TextField>(finder);
    final ink = Theme.of(tester.element(finder)).colorScheme.onSurface;
    expect(note.style?.color, ink);
    expect(note.decoration?.hintText, 'Add note');
    expect(note.focusNode?.hasFocus, isTrue);
    expect(find.text('Note'), findsOneWidget);
  });

  testWidgets('a note that already has text shows open', (tester) async {
    final note = controller()..text = 'Read later';
    await tester.pumpWidget(body(urlDraft: 'example.com', note: note));

    expect(find.text('Read later'), findsOneWidget);
  });
}
