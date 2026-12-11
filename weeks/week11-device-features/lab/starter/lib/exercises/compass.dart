// Lab 11, Task 6 — "Your own design": a compass.
//
// Only the interface is given. The requirement is in the lab README
// (Task 6). Write in this file:
//   - a class that implements CompassService with the magnetometer of
//     sensors_plus (look up the API in the sensors_plus documentation);
//   - a widget that shows which way the phone points, for example
//     "E · 90°", and gets its CompassService from outside;
// and in test/exercises/compass_test.dart a fake CompassService and one
// widget test. Record your decisions in DECISIONS.md.
//
// TODO(lab): Task 6 — your implementation, your widget, your test.

/// Which way the top of the phone points.
abstract interface class CompassService {
  /// Headings in degrees clockwise from magnetic north: 0 is north, 90 is
  /// east, 180 is south, 270 is west. The sensor runs while someone
  /// listens; cancelling the subscription releases it.
  Stream<double> headings();
}
