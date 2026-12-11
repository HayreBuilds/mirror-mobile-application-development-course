import 'dart:async';

import 'package:campus_companion/core/device/permission_service.dart';
import 'package:campus_companion/exercises/lecture_device.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sensors_plus/sensors_plus.dart';

/// Answers every request with [outcome] and records what the code asked.
class FakePermissionService implements PermissionService {
  FakePermissionService(this.outcome);

  final PermissionOutcome outcome;
  final List<Permission> requested = [];
  int settingsOpened = 0;

  @override
  Future<PermissionOutcome> request(Permission permission) async {
    requested.add(permission);
    return outcome;
  }

  @override
  Future<bool> openSettings() async {
    settingsOpened++;
    return true;
  }
}

void main() {
  group('FlipDetector', () {
    late StreamController<AccelerometerEvent> events;
    late int flips;

    AccelerometerEvent z(double value) =>
        AccelerometerEvent(0, 0, value, DateTime(2026));

    setUp(() {
      events = StreamController<AccelerometerEvent>();
      flips = 0;
    });

    tearDown(() => events.close());

    FlipDetector detector() =>
        FlipDetector(onFaceDown: () => flips++, events: events.stream)..start();

    test('a phone lying face up does not fire', () async {
      final d = detector();
      events.add(z(9.8));
      await pumpEventQueue();

      expect(flips, 0);
      await d.stop();
    });

    test('turning the phone face down fires once', () async {
      final d = detector();
      events
        ..add(z(9.8))
        ..add(z(-9.8))
        ..add(z(-9.6)); // still face down: no second call
      await pumpEventQueue();

      expect(flips, 1);
      await d.stop();
    });

    test('face up in between makes the next turn fire again', () async {
      final d = detector();
      for (final value in [-9.8, -9.6, 0.3, 9.8, -9.7, -6.5]) {
        events.add(z(value));
      }
      await pumpEventQueue();

      expect(flips, 2);
      await d.stop();
    });

    test('stop cancels the subscription', () async {
      final d = detector();
      await d.stop();
      events.add(z(-9.8));
      await pumpEventQueue();

      expect(flips, 0);
    });
  });

  group('checkCamera', () {
    test('no camera: the permission is not even requested', () async {
      final permissions = FakePermissionService(PermissionOutcome.granted);

      final access = await checkCamera(
        deviceHasCamera: false,
        permissions: permissions,
      );

      expect(access, CameraAccess.noCamera);
      expect(permissions.requested, isEmpty);
    });

    test('each permission outcome has its own result', () async {
      Future<CameraAccess> check(PermissionOutcome outcome) => checkCamera(
        deviceHasCamera: true,
        permissions: FakePermissionService(outcome),
      );

      expect(await check(PermissionOutcome.granted), CameraAccess.ready);
      expect(await check(PermissionOutcome.denied), CameraAccess.refused);
      expect(
        await check(PermissionOutcome.permanentlyDenied),
        CameraAccess.blocked,
      );
    });
  });

  group('CameraAccessCard', () {
    Future<void> pumpCard(WidgetTester tester, PermissionService p) =>
        tester.pumpWidget(
          MaterialApp(
            home: Scaffold(body: CameraAccessCard(permissions: p)),
          ),
        );

    testWidgets('a blocked camera offers Open settings, which opens them', (
      tester,
    ) async {
      final permissions = FakePermissionService(
        PermissionOutcome.permanentlyDenied,
      );
      await pumpCard(tester, permissions);

      await tester.tap(find.text('Check the camera'));
      await tester.pumpAndSettle();
      expect(find.text('The camera is blocked for this app.'), findsOneWidget);

      await tester.tap(find.text('Open settings'));
      await tester.pump();

      expect(permissions.settingsOpened, 1);
    });

    testWidgets('a refused camera does not offer the settings', (tester) async {
      await pumpCard(tester, FakePermissionService(PermissionOutcome.denied));

      await tester.tap(find.text('Check the camera'));
      await tester.pumpAndSettle();

      expect(
        find.text('Camera permission was refused. Try again.'),
        findsOneWidget,
      );
      expect(find.text('Open settings'), findsNothing);
    });
  });

  testWidgets('removing FlipCounter cancels its sensor subscription', (
    tester,
  ) async {
    var listening = false;
    final events = StreamController<AccelerometerEvent>(
      onListen: () => listening = true,
      onCancel: () => listening = false,
    );
    addTearDown(events.close);

    await tester.pumpWidget(
      MaterialApp(home: FlipCounter(events: events.stream)),
    );
    expect(listening, isTrue);

    events.add(AccelerometerEvent(0, 0, -9.8, DateTime(2026)));
    await tester.pump();
    expect(find.text('Turned face down: 1'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    expect(listening, isFalse); // dispose ran and stopped the detector
  });

  testWidgets('ProfileAvatar shows the initials when the image fails', (
    tester,
  ) async {
    // In a widget test every HTTP request answers 400.
    await tester.pumpWidget(
      const MaterialApp(
        home: ProfileAvatar(
          url: 'http://localhost/people/hana.jpg',
          name: 'Hana Girma',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('HG'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
