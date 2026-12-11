import 'package:geolocator/geolocator.dart'; // ignore: unused_import — used from Task 3
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network/app_exception.dart';
import 'permission_service.dart'; // ignore: unused_import — used from Task 3

part 'location_service.g.dart';

/// A position as the app needs it: no plugin types above this line.
class Place {
  const Place({required this.latitude, required this.longitude, this.label});

  final double latitude;
  final double longitude;

  /// A human-readable address, when one could be resolved.
  final String? label;

  /// Six decimal places is roughly 0.1 m — more than enough, and short
  /// enough to display.
  String get coordinates =>
      '${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)}';

  @override
  String toString() => label ?? coordinates;
}

abstract interface class LocationService {
  /// The device's current position.
  ///
  /// Throws [ValidationException] when location is switched off or the
  /// permission was refused this time — both are things the user can fix
  /// in the app. Throws [PermissionBlockedException] when the permission
  /// is permanently refused: only the system settings can change that.
  Future<Place> current();
}

class GeolocatorLocationService implements LocationService {
  const GeolocatorLocationService();

  // TODO(lab): Task 3 — the four paths and their messages are in the
  // lab. Location switched off or refused this time: ValidationException.
  // Refused permanently: PermissionBlockedException. Otherwise one
  // reading with medium accuracy and a time limit.
  @override
  Future<Place> current() async {
    throw UnimplementedError();
  }
}

@riverpod
LocationService locationService(Ref ref) => const GeolocatorLocationService();
