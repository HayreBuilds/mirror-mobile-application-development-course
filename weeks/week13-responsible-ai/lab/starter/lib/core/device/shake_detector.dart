import 'dart:async';
import 'dart:math';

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
  DateTime _last = DateTime.fromMillisecondsSinceEpoch(0);

  void start({DateTime Function()? clock}) {
    final now = clock ?? DateTime.now;
    _subscription = _events.listen((event) {
      final magnitude = sqrt(
        event.x * event.x + event.y * event.y + event.z * event.z,
      );
      if (magnitude < threshold) return;
      final at = now();
      if (at.difference(_last) < cooldown) return;
      _last = at;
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
