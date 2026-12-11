import 'package:campus_companion/core/router/router.dart';
import 'package:campus_companion/features/notes/data/notes_notifier.dart';
import 'package:campus_companion/features/notes/presentation/widgets/note_tile.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers.dart';

void main() {
  /// Adds notes through the notifier so the tests do not depend on the
  /// editor. Reads the container from the running app.
  Future<void> addNotes(WidgetTester tester, List<String> titles) async {
    final container = readContainer(tester);
    final notifier = container.read(notesProvider.notifier);
    for (final t in titles) {
      await notifier.add(title: t, body: 'body of $t');
    }
    await tester.pumpAndSettle();
  }

  testWidgets('swipe left deletes a note and Undo restores it', (tester) async {
    await pumpApp(tester, initialLocation: Routes.notes);
    await addNotes(tester, ['Alpha', 'Beta']);
    expect(find.text('Alpha'), findsOneWidget);

    // Dismissible: drag most of the tile width to the left.
    await tester.drag(find.text('Alpha'), const Offset(-500, 0));
    await tester.pumpAndSettle();

    expect(find.text('Alpha'), findsNothing);
    expect(find.text('Deleted "Alpha"'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Alpha'), findsOneWidget);
  });

  testWidgets('long-press drag onto the pin zone pins the note', (
    tester,
  ) async {
    await pumpApp(tester, initialLocation: Routes.notes);
    await addNotes(tester, ['Alpha']);

    // LongPressDraggable: press, wait past the long-press timeout, move
    // over the target, release.
    final start = tester.getCenter(find.text('Alpha'));
    final target = tester.getCenter(find.text('Drop to pin / unpin'));
    final gesture = await tester.startGesture(start);
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    await gesture.moveTo(target);
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    expect(find.byTooltip('Unpin'), findsOneWidget);
  });

  testWidgets('long-press drag onto the delete zone deletes the note', (
    tester,
  ) async {
    await pumpApp(tester, initialLocation: Routes.notes);
    await addNotes(tester, ['Alpha']);

    final start = tester.getCenter(find.text('Alpha'));
    final target = tester.getCenter(find.text('Drop to delete'));
    final gesture = await tester.startGesture(start);
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    await gesture.moveTo(target);
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    expect(find.byType(NoteTile), findsNothing);
    expect(find.text('Deleted "Alpha"'), findsOneWidget);
    expect(find.widgetWithText(SnackBarAction, 'Undo'), findsOneWidget);
  });

  testWidgets('the pinned tile is highlighted', (tester) async {
    await pumpApp(tester, initialLocation: Routes.notes);
    await addNotes(tester, ['Alpha']);

    await tester.tap(find.byTooltip('Pin'));
    await tester.pumpAndSettle(); // let the AnimatedContainer finish

    final container = tester.widget<AnimatedContainer>(
      find.descendant(
        of: find.byType(NoteTile),
        matching: find.byType(AnimatedContainer),
      ),
    );
    expect(container.decoration, isNotNull);
  });
}
