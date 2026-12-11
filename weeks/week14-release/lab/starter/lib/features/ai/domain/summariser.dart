import 'summary.dart';

/// What the app needs from a summariser.
///
/// Deliberately provider-agnostic: an on-device model, a cloud API and
/// the offline stub all satisfy it, so the feature can be built, tested
/// and demonstrated without choosing a vendor — and without sending any
/// user text anywhere by default.
abstract interface class Summariser {
  /// A short summary of [text].
  ///
  /// Implementations must:
  ///  - never send more than [text] (no identifiers, no other notes);
  ///  - throw an [AppException] subtype on failure so the UI can react;
  ///  - be safe to call with an empty or very short input.
  Future<Summary> summarise(String text);

  /// True when this implementation sends the text off the device. The UI
  /// asks the user before using such an implementation.
  bool get sendsDataOffDevice;
}
