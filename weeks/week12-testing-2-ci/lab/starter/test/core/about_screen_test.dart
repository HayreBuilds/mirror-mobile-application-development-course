import 'package:campus_companion/core/presentation/about_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('About loads the bundled JSON with a FutureBuilder', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AboutScreen()));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Campus Companion'), findsWidgets);
    expect(find.textContaining('Version 0.8.0'), findsOneWidget);
    expect(find.text('Betsegaw Lemma'), findsOneWidget);
  });
}
