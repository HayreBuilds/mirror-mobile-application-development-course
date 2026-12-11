import 'package:campus_companion/core/router/router.dart';
import 'package:campus_companion/features/notes/presentation/note_editor_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers.dart';

void main() {
  Future<void> openNewNote(WidgetTester tester) async {
    await pumpApp(tester, initialLocation: Routes.notes);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.byType(NoteEditorScreen), findsOneWidget);
  }

  IconButton saveButton(WidgetTester tester) => tester.widget<IconButton>(
    find.ancestor(
      of: find.byIcon(Icons.check),
      matching: find.byType(IconButton),
    ),
  );

  testWidgets('Save is disabled until the title is valid', (tester) async {
    await openNewNote(tester);
    expect(saveButton(tester).onPressed, isNull);

    await tester.enterText(find.widgetWithText(TextField, 'Title'), 'Plan');
    await tester.pump();
    expect(saveButton(tester).onPressed, isNotNull);
  });

  testWidgets('an empty title shows a validation message after interaction', (
    tester,
  ) async {
    await openNewNote(tester);

    await tester.enterText(find.widgetWithText(TextField, 'Title'), 'x');
    await tester.pump();
    await tester.enterText(find.widgetWithText(TextField, 'Title'), '');
    await tester.pump();

    expect(find.text('A title is required'), findsOneWidget);
  });

  testWidgets('a title over the limit is rejected', (tester) async {
    await openNewNote(tester);

    // maxLength stops typing at the limit, so use the validator directly
    // by setting a longer value through the controller.
    final field = tester.widget<TextField>(
      find.widgetWithText(TextField, 'Title'),
    );
    field.controller!.text = 'x' * (NoteEditorScreen.maxTitleLength + 5);
    await tester.pump();

    expect(saveButton(tester).onPressed, isNull);
  });

  testWidgets('Enter in the title moves focus to the body', (tester) async {
    await openNewNote(tester);

    await tester.enterText(find.widgetWithText(TextField, 'Title'), 'Plan');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();

    final body = tester.widget<TextField>(
      find.widgetWithText(TextField, 'Note'),
    );
    expect(body.focusNode!.hasFocus, isTrue);
  });
}
