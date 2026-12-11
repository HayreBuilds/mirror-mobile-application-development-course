import 'package:campus_companion/features/ai/data/stub_summariser.dart';
import 'package:campus_companion/features/ai/data/summariser_provider.dart';
import 'package:campus_companion/features/ai/domain/summariser.dart';
import 'package:campus_companion/features/ai/domain/summary.dart';
import 'package:campus_companion/features/ai/presentation/summary_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// A summariser that claims to send data off the device, so the consent
/// dialog is required before it runs.
class RecordingCloudSummariser implements Summariser {
  int calls = 0;

  @override
  bool get sendsDataOffDevice => true;

  @override
  Future<Summary> summarise(String text) async {
    calls++;
    return const Summary(
      text: 'cloud summary',
      source: SummarySource.cloud,
      model: 'm',
    );
  }
}

void main() {
  Future<void> pumpSheet(
    WidgetTester tester, {
    required Summariser summariser,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [summariserProvider.overrideWithValue(summariser)],
        child: const MaterialApp(
          home: Scaffold(
            body: SummarySheet(
              noteText: 'Meet Abel at the library. Bring the notes.',
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('the offline summariser runs without asking', (tester) async {
    await pumpSheet(tester, summariser: const StubSummariser());

    await tester.tap(find.text('Summarise'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Meet Abel at the library.'), findsOneWidget);
    expect(find.textContaining('Offline stub'), findsOneWidget);
  });

  testWidgets('a cloud summariser asks before sending anything', (
    tester,
  ) async {
    final cloud = RecordingCloudSummariser();
    await pumpSheet(tester, summariser: cloud);

    await tester.tap(find.text('Summarise'));
    await tester.pumpAndSettle();

    expect(find.text('Send this note to a cloud model?'), findsOneWidget);
    expect(cloud.calls, 0, reason: 'nothing may be sent before consent');

    await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
    await tester.pumpAndSettle();
    expect(cloud.calls, 0);

    await tester.tap(find.text('Summarise'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Send'));
    await tester.pumpAndSettle();

    expect(cloud.calls, 1);
    expect(find.text('cloud summary'), findsOneWidget);
  });

  testWidgets('the summary is always labelled', (tester) async {
    await pumpSheet(tester, summariser: const StubSummariser());

    await tester.tap(find.text('Summarise'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Summarised automatically'), findsOneWidget);
    expect(find.textContaining('Check it against the note'), findsOneWidget);
  });

  // TODO(lab): Task 4c — write this test first, run it, and see it fail
  // before you change summary_sheet.dart. The requirement:
  //  - a fake Summariser whose summarise throws a ServerException with a
  //    message of your choice (it does not send data off the device);
  //  - open a new note in the app with pumpApp from ../../helpers.dart
  //    (initialLocation: Routes.notes, and an override of
  //    summariserProvider), type a title and a body, open the summary
  //    sheet with the 'Summarise' tooltip and tap its Summarise button;
  //  - check that the sheet shows your message and no disclosure line;
  //  - close the sheet and check that the body field still holds exactly
  //    the text you typed.
}
