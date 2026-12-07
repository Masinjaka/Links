import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/shared/presentation/widgets/app_toaster.dart';

/// A page that opens a bottom sheet, from which toasts are shown.
Future<BuildContext> _openSheet(WidgetTester tester) async {
  late BuildContext sheet;
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => showModalBottomSheet<void>(
            context: context,
            builder: (context) {
              sheet = context;
              return const SizedBox(height: 300);
            },
          ),
          child: const Text('open'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return sheet;
}

void main() {
  testWidgets('a toast shows over a bottom sheet and hides by itself', (
    tester,
  ) async {
    final sheet = await _openSheet(tester);

    showAppToast(sheet, 'Saved', tone: AppToastTone.info);
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_outline_rounded), findsOneWidget);

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('app-toast')), findsNothing);
  });

  testWidgets('errors show their friendly message; a tap dismisses', (
    tester,
  ) async {
    final sheet = await _openSheet(tester);

    showErrorToast(sheet, StateError('raw detail'));
    await tester.pumpAndSettle();
    expect(find.text('Something went wrong. Try again.'), findsOneWidget);
    expect(find.textContaining('raw detail'), findsNothing);

    await tester.tap(find.byKey(const Key('app-toast')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('app-toast')), findsNothing);
  });

  testWidgets('one toast at a time; a repeat while shown is ignored', (
    tester,
  ) async {
    final sheet = await _openSheet(tester);

    showAppToast(sheet, 'First');
    showAppToast(sheet, 'First');
    await tester.pumpAndSettle();
    expect(find.text('First'), findsOneWidget);

    showAppToast(sheet, 'Second');
    await tester.pumpAndSettle();
    expect(find.text('First'), findsNothing);
    expect(find.text('Second'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets('an action closes the toast and reports the tap', (tester) async {
    final sheet = await _openSheet(tester);

    final undone = showAppToast(sheet, 'Deleted', actionLabel: 'Undo');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('app-toast-action')));
    await tester.pumpAndSettle();

    expect(await undone, isTrue);
    expect(find.byKey(const Key('app-toast')), findsNothing);
  });

  testWidgets('without a tap the action toast reports false', (tester) async {
    final sheet = await _openSheet(tester);

    final undone = showAppToast(sheet, 'Deleted', actionLabel: 'Undo');
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();

    expect(await undone, isFalse);
  });
}
