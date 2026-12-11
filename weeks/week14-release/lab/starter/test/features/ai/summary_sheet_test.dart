import 'package:campus_companion/core/network/app_exception.dart';
import 'package:campus_companion/core/router/router.dart';
import 'package:campus_companion/features/ai/data/stub_summariser.dart';
import 'package:campus_companion/features/ai/data/summariser_provider.dart';
import 'package:campus_companion/features/ai/domain/summariser.dart';
import 'package:campus_companion/features/ai/domain/summary.dart';
import 'package:campus_companion/features/ai/presentation/summary_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers.dart';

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

/// A summariser that always fails, as a real model does when it is slow,
/// rate-limited or down.
class FailingSummariser implements Summariser {
  @override
  bool get sendsDataOffDevice => false;

  @override
  Future<Summary> summarise(String text) async =>
      throw const ServerException(503, 'The summary service is busy');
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

  testWidgets('when the summariser fails, the sheet shows the error and the '
      'note is unchanged', (tester) async {
    await pumpApp(
      tester,
      initialLocation: Routes.notes,
      overrides: [summariserProvider.overrideWithValue(FailingSummariser())],
    );
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    const body = 'Meet Abel at the library. Bring the notes.';
    await tester.enterText(find.widgetWithText(TextField, 'Title'), 'Library');
    await tester.enterText(find.byType(TextField).last, body);

    await tester.tap(find.byTooltip('Summarise'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Summarise'));
    await tester.pumpAndSettle();

    expect(find.text('The summary service is busy'), findsOneWidget);
    expect(find.textContaining('Summarised automatically'), findsNothing);

    // Close the sheet: the note in the editor is exactly what was typed.
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    expect(find.byType(SummarySheet), findsNothing);
    final bodyField = tester.widget<TextField>(find.byType(TextField).last);
    expect(bodyField.controller!.text, body);
  });
}
