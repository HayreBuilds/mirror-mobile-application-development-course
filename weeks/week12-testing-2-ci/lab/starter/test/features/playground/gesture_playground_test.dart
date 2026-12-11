import 'package:campus_companion/features/playground/presentation/gesture_playground_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

  testWidgets('TapCounter counts taps, double taps and long presses', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(const TapCounter()));

    await tester.tap(find.byType(TapCounter));
    // With onDoubleTap set, a single tap is confirmed only after the
    // double-tap window passes.
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('Taps: 1'), findsOneWidget);

    await tester.tap(find.byType(TapCounter));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.byType(TapCounter));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('Double taps: 1'), findsOneWidget);

    await tester.longPress(find.byType(TapCounter));
    await tester.pump();
    expect(find.textContaining('Long presses: 1'), findsOneWidget);
  });

  testWidgets('dragging moves the box and double tap resets it', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(const MovableScalableBox()));

    // A raw pointer sequence: down, one move, up. (tester.drag splits the
    // movement to handle touch slop, which the scale recogniser reports
    // differently.)
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Drag me')),
    );
    await gesture.moveBy(const Offset(40, 30));
    await gesture.up();
    await tester.pump();
    expect(find.textContaining('Offset: (40, 30)'), findsOneWidget);

    await tester.tap(find.text('Drag me'));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.text('Drag me'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('Offset: (0, 0)'), findsOneWidget);
  });

  testWidgets('the reset button fades in after a move and resets the box', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(wrap(const MovableScalableBox()));
    double opacity() => tester
        .widget<AnimatedOpacity>(
          find.descendant(
            of: find.byType(MovableScalableBox),
            matching: find.byType(AnimatedOpacity),
          ),
        )
        .opacity;

    // Hidden at the start: invisible, and not in the semantics tree.
    expect(opacity(), 0);
    expect(find.bySemanticsLabel('Reset the box'), findsNothing);

    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Drag me')),
    );
    await gesture.moveBy(const Offset(40, 30));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(opacity(), 1);

    await tester.tap(find.bySemanticsLabel('Reset the box'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Offset: (0, 0)'), findsOneWidget);
    expect(opacity(), 0);
    semantics.dispose();
  });

  testWidgets('InkWell and InkResponse report taps', (tester) async {
    await tester.pumpWidget(wrap(const InkDemo()));

    await tester.tap(find.text('InkResponse'));
    await tester.pump();
    expect(find.text('Last tapped: InkResponse'), findsOneWidget);
  });

  testWidgets('the playground screen renders all sections', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: GesturePlaygroundScreen()));
    expect(find.byType(TapCounter), findsOneWidget);
    expect(find.byType(MovableScalableBox), findsOneWidget);
    expect(find.byType(InkDemo), findsOneWidget);
  });
}
