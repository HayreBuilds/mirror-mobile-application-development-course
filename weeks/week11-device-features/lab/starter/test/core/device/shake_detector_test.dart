import 'dart:async';

import 'package:campus_companion/core/device/shake_detector.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sensors_plus/sensors_plus.dart';

void main() {
  late StreamController<AccelerometerEvent> events;
  late int shakes;
  late DateTime clock;

  AccelerometerEvent reading(double magnitudeOnX) =>
      AccelerometerEvent(magnitudeOnX, 0, 0, DateTime.now());

  ShakeDetector detector({double threshold = 18}) => ShakeDetector(
        onShake: () => shakes++,
        threshold: threshold,
        events: events.stream,
      )..start(clock: () => clock);

  setUp(() {
    events = StreamController<AccelerometerEvent>();
    shakes = 0;
    clock = DateTime(2026);
  });

  tearDown(() => events.close());

  // TODO(lab): Task 2a — write the test 'a reading below the threshold
  // does not trigger' here, BEFORE you change start(). Use detector(),
  // reading(...) and pumpEventQueue() as the tests below do; run it and
  // see it fail.

  test('a strong reading triggers one shake', () async {
    final d = detector();
    events.add(reading(25));
    await pumpEventQueue();

    expect(shakes, 1);
    await d.stop();
  });

  test('readings inside the cool-down do not trigger again', () async {
    final d = detector();
    events.add(reading(25));
    await pumpEventQueue();
    clock = clock.add(const Duration(milliseconds: 200));
    events.add(reading(30));
    await pumpEventQueue();

    expect(shakes, 1);
    await d.stop();
  });

  test('a shake after the cool-down triggers again', () async {
    final d = detector();
    events.add(reading(25));
    await pumpEventQueue();
    clock = clock.add(const Duration(seconds: 2));
    events.add(reading(25));
    await pumpEventQueue();

    expect(shakes, 2);
    await d.stop();
  });

  test('stop cancels the subscription', () async {
    final d = detector();
    await d.stop();

    events.add(reading(30));
    await pumpEventQueue();

    expect(shakes, 0);
  });
}
