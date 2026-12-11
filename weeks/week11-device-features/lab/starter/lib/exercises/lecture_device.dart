// Week 11 lecture example: a flip detector and a camera check.
//
// Similar to the lab tasks, but not the same:
// - FlipDetector reads the accelerometer like the lab's ShakeDetector,
//   but fires once when the phone is turned face down, and not again
//   until it was face up in between (no clock, no cool-down);
// - checkCamera checks the device first and the permission second, like
//   the lab's location service, but RETURNS a value for each outcome
//   instead of throwing;
// - CameraAccessCard offers "Open settings" as a button in a card; the
//   lab offers it as a snackbar action;
// - ProfileAvatar shows a remote picture in a circle and falls back to
//   the person's initials; the lab's board shows a square photo with an
//   icon as the fallback.
//
// Run it on a phone:
//   flutter run -t lib/exercises/lecture_device.dart
// Tests: test/exercises/lecture_device_test.dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../core/device/permission_service.dart';

/// Calls [onFaceDown] when the phone is turned face down.
class FlipDetector {
  FlipDetector({
    required this.onFaceDown,
    this.limit = 7,
    Stream<AccelerometerEvent>? events,
  }) : _events =
           events ??
           accelerometerEventStream(samplingPeriod: SensorInterval.uiInterval);

  final void Function() onFaceDown;

  /// Face down means z is below -limit. A phone lying face down on a
  /// table measures about -9.8 (gravity) on z; face up, about +9.8.
  final double limit;

  final Stream<AccelerometerEvent> _events;
  StreamSubscription<AccelerometerEvent>? _subscription;
  bool _faceDown = false;

  void start() {
    debugPrint('flip detector started');
    _subscription = _events.listen((event) {
      final down = event.z < -limit;
      if (down && !_faceDown) onFaceDown(); // only on the change to "down"
      _faceDown = down;
    });
  }

  /// A live subscription keeps the sensor powered.
  Future<void> stop() async {
    debugPrint('flip detector stopped');
    await _subscription?.cancel();
    _subscription = null;
  }
}

/// What the camera check found.
enum CameraAccess { ready, noCamera, refused, blocked }

/// The device first, the permission second: asking for a permission is
/// pointless when there is no camera at all.
Future<CameraAccess> checkCamera({
  required bool deviceHasCamera,
  required PermissionService permissions,
}) async {
  if (!deviceHasCamera) return CameraAccess.noCamera;
  final outcome = await permissions.request(Permission.camera);
  return switch (outcome) {
    PermissionOutcome.granted => CameraAccess.ready,
    PermissionOutcome.denied => CameraAccess.refused,
    PermissionOutcome.permanentlyDenied => CameraAccess.blocked,
  };
}

String cameraMessage(CameraAccess access) => switch (access) {
  CameraAccess.ready => 'The camera is ready',
  CameraAccess.noCamera => 'This device has no camera',
  CameraAccess.refused => 'Camera permission was refused. Try again.',
  CameraAccess.blocked => 'The camera is blocked for this app.',
};

/// A card that checks the camera and, when it is blocked, offers the
/// system settings. The permission service comes in through the
/// constructor, so a test can pass a fake.
class CameraAccessCard extends StatefulWidget {
  const CameraAccessCard({
    super.key,
    required this.permissions,
    this.deviceHasCamera = true,
  });

  final PermissionService permissions;
  final bool deviceHasCamera;

  @override
  State<CameraAccessCard> createState() => _CameraAccessCardState();
}

class _CameraAccessCardState extends State<CameraAccessCard> {
  CameraAccess? _access;

  Future<void> _check() async {
    final access = await checkCamera(
      deviceHasCamera: widget.deviceHasCamera,
      permissions: widget.permissions,
    );
    if (mounted) setState(() => _access = access);
  }

  @override
  Widget build(BuildContext context) {
    final access = _access;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(access == null ? 'Not checked yet' : cameraMessage(access)),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: _check,
              child: const Text('Check the camera'),
            ),
            // Asking again does nothing once the camera is blocked; only
            // the settings screen helps.
            if (access == CameraAccess.blocked)
              TextButton(
                onPressed: () => widget.permissions.openSettings(),
                child: const Text('Open settings'),
              ),
          ],
        ),
      ),
    );
  }
}

/// Counts how often the phone was turned face down. It owns a
/// FlipDetector, so it starts it in initState and stops it in dispose.
class FlipCounter extends StatefulWidget {
  const FlipCounter({super.key, this.events});

  /// Readings for a test; null means the real accelerometer.
  final Stream<AccelerometerEvent>? events;

  @override
  State<FlipCounter> createState() => _FlipCounterState();
}

class _FlipCounterState extends State<FlipCounter> {
  late final FlipDetector _detector;
  var _flips = 0;

  @override
  void initState() {
    super.initState();
    _detector = FlipDetector(
      onFaceDown: () => setState(() => _flips++),
      events: widget.events,
    )..start();
  }

  @override
  void dispose() {
    _detector.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Text('Turned face down: $_flips');
}

/// A person's picture from a URL, in a circle. A remote image can fail
/// or be slow, so the initials stand in for it in both cases.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({required this.url, required this.name, super.key});

  final String url;
  final String name;

  static const size = 40.0;

  String get _initials => name
      .split(' ')
      .where((part) => part.isNotEmpty)
      .take(2)
      .map((part) => part[0].toUpperCase())
      .join();

  @override
  Widget build(BuildContext context) {
    final initials = CircleAvatar(radius: size / 2, child: Text(_initials));
    return ClipOval(
      child: Image.network(
        url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        // Called instead of reporting an error when the image fails.
        errorBuilder: (context, error, stack) => initials,
        // Called for every chunk; progress is null once it has loaded.
        loadingBuilder: (context, child, progress) =>
            progress == null ? child : initials,
      ),
    );
  }
}

void main() {
  runApp(
    const MaterialApp(
      home: Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CameraAccessCard(permissions: PluginPermissionService()),
              SizedBox(height: 24),
              FlipCounter(),
            ],
          ),
        ),
      ),
    ),
  );
}
