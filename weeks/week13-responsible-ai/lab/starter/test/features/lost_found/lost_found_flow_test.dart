import 'package:campus_companion/core/router/router.dart';
import 'package:campus_companion/features/auth/domain/app_user.dart';
import 'package:campus_companion/features/auth/presentation/sign_in_screen.dart';
import 'package:campus_companion/features/lost_found/presentation/lost_found_screen.dart';
import 'package:campus_companion/features/lost_found/presentation/new_lost_item_screen.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers.dart';

void main() {
  testWidgets('a signed-out user is redirected to sign in', (tester) async {
    await pumpApp(tester, initialLocation: Routes.lostFound);

    expect(find.byType(SignInScreen), findsOneWidget);
    expect(find.byType(LostFoundScreen), findsNothing);
  });

  testWidgets('a signed-in user sees the board', (tester) async {
    await pumpApp(
      tester,
      initialLocation: Routes.lostFound,
      overrides: signedInOverrides(),
    );

    expect(find.byType(LostFoundScreen), findsOneWidget);
    expect(find.text('Nothing posted yet. Tap + to add.'), findsOneWidget);
  });

  testWidgets('posting adds an item to the live list', (tester) async {
    final firestore = FakeFirebaseFirestore();
    await pumpApp(
      tester,
      initialLocation: Routes.lostFound,
      overrides: signedInOverrides(firestore: firestore),
    );

    await tester.tap(find.byTooltip('New post'));
    await tester.pumpAndSettle();
    expect(find.byType(NewLostItemScreen), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'What is it?'),
      'Blue backpack',
    );
    await tester.tap(find.byTooltip('Save'));
    await tester.pumpAndSettle();

    expect(find.byType(NewLostItemScreen), findsNothing);
    expect(find.text('Blue backpack'), findsOneWidget);
    expect(find.textContaining('Lost · Sara Bekele'), findsOneWidget);
  });

  testWidgets('an empty title is rejected before writing', (tester) async {
    final firestore = FakeFirebaseFirestore();
    await pumpApp(
      tester,
      initialLocation: Routes.newLostItem,
      overrides: signedInOverrides(firestore: firestore),
    );

    await tester.tap(find.byTooltip('Save'));
    await tester.pump();

    expect(find.text('A title is required'), findsOneWidget);
    expect((await firestore.collection('lost_found').get()).docs, isEmpty);
  });

  testWidgets('only my own posts show the actions menu', (tester) async {
    final firestore = FakeFirebaseFirestore();
    await firestore.collection('lost_found').add({
      'title': "Abel's phone",
      'description': '',
      'status': 'found',
      'authorUid': 'abel',
      'authorName': 'Abel',
      'createdAt': DateTime(2026, 10, 1),
    });
    await pumpApp(
      tester,
      initialLocation: Routes.lostFound,
      overrides: signedInOverrides(firestore: firestore),
    );
    await tester.pumpAndSettle();

    expect(find.text("Abel's phone"), findsOneWidget);
    expect(find.byTooltip('Post actions'), findsNothing);
  });

  testWidgets('signing out redirects away from the board', (tester) async {
    final auth = FakeAuthRepository(
      const AppUser(uid: 'sara', email: 's@aau.edu.et'),
    );
    await pumpApp(
      tester,
      initialLocation: Routes.lostFound,
      overrides: signedInOverrides(auth: auth),
    );
    expect(find.byType(LostFoundScreen), findsOneWidget);

    await auth.signOut();
    await tester.pumpAndSettle();

    expect(find.byType(SignInScreen), findsOneWidget);
  });
}
