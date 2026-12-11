import 'package:campus_companion/core/router/router.dart';
import 'package:campus_companion/features/profile/data/profile_notifier.dart';
import 'package:campus_companion/features/profile/domain/profile.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  testWidgets('the drawer header shows the profile name', (tester) async {
    await pumpApp(
      tester,
      initialLocation: Routes.events,
      overrides: [
        // Override the notifier's initial state with a fixed profile.
        profileProvider.overrideWithValue(const Profile(name: 'Test User')),
      ],
    );

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();

    expect(find.text('Test User'), findsOneWidget);
  });
}
