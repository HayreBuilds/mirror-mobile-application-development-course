import 'dart:async';
import 'dart:math'; // ignore: unused_import — used from Task 2

import 'package:sensors_plus/sensors_plus.dart';

/// Reports a shake when the accelerometer reading exceeds a threshold.
///
/// The accelerometer emits many events per second, so the detector keeps
/// a cool-down period; otherwise one shake would fire a dozen times.
class ShakeDetector {
  ShakeDetector({
    required this.onShake,
    this.threshold = 18,
    this.cooldown = const Duration(seconds: 1),
    Stream<AccelerometerEvent>? events,
  }) : _events =
           events ??
           accelerometerEventStream(samplingPeriod: SensorInterval.uiInterval);

  /// Called once per detected shake.
  final void Function() onShake;

  /// Magnitude in m/s² above which a reading counts as a shake. Gravity
  /// alone is about 9.8, so the threshold must be well above that.
  final double threshold;

  final Duration cooldown;
  final Stream<AccelerometerEvent> _events;

  StreamSubscription<AccelerometerEvent>? _subscription;
  // ignore: unused_field — read once Task 2 is done
  DateTime _last = DateTime.fromMillisecondsSinceEpoch(0);

  // TODO(lab): Task 2 — this first version reports EVERY reading as a
  // shake. The requirement (threshold, cool-down) is in the lab, and
  // test/core/device/shake_detector_test.dart is the contract. Write the
  // missing test there first and see it fail.
  void start({DateTime Function()? clock}) {
    final now = clock ?? DateTime.now;
    _subscription = _events.listen((event) {
      _last = now();
      onShake();
    });
  }

  /// Always call this from dispose: a sensor subscription keeps the
  /// sensor awake and drains the battery.
  Future<void> stop() async {
    await _subscription?.cancel();
    _subscription = null;
  }
}
