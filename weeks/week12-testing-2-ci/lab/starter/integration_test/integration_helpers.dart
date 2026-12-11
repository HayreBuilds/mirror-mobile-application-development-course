// Helpers shared by the integration tests in this folder.
import 'package:flutter_test/flutter_test.dart';

/// Pumps frames until [finder] finds a widget, or fails after [timeout].
///
/// `pumpAndSettle` stops as soon as no frame is scheduled. An answer from
/// a real database or server can arrive later than that, so a test that
/// waits for real data uses this loop instead.
Future<void> pumpUntilFound(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 10),
}) async {
  final end = DateTime.now().add(timeout);
  while (finder.evaluate().isEmpty) {
    if (DateTime.now().isAfter(end)) {
      throw TestFailure('Nothing found after $timeout: $finder');
    }
    await tester.pump(const Duration(milliseconds: 100));
  }
}
