import 'package:campus_companion/core/router/router.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers.dart';

void main() {
  // In a widget test every HTTP request answers 400, so any
  // Image.network here fails to load, as a broken link would on a phone.
  testWidgets('a photo that fails to load shows the fallback icon', (
    tester,
  ) async {
    final firestore = FakeFirebaseFirestore();
    await firestore.collection('lost_found').add({
      'title': 'Red umbrella',
      'description': '',
      'status': 'found',
      'authorUid': 'abel',
      'authorName': 'Abel',
      'createdAt': DateTime(2026, 10, 1),
      'photoUrl': 'http://localhost:9199/lost_found/abel/missing.jpg',
    });
    await pumpApp(
      tester,
      initialLocation: Routes.lostFound,
      overrides: signedInOverrides(firestore: firestore),
    );
    await tester.pumpAndSettle();

    expect(find.text('Red umbrella'), findsOneWidget);
    expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);
    // The failure was handled by the screen, not reported as an error.
    expect(tester.takeException(), isNull);
  });
}
