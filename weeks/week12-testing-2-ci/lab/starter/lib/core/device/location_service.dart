import 'package:geolocator/geolocator.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network/app_exception.dart';
import 'permission_service.dart';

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

  @override
  Future<Place> current() async {
    // Two separate things: the device's location setting, and this app's
    // permission. Check the setting first — asking for permission is
    // pointless while location is off.
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const ValidationException('Turn on location on the device first');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      throw const PermissionBlockedException(
        'Location is blocked for this app. Allow it in the system settings.',
      );
    }
    if (permission == LocationPermission.denied) {
      throw const ValidationException('Location permission was refused');
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: Duration(seconds: 15),
      ),
    );
    return Place(latitude: position.latitude, longitude: position.longitude);
  }
}

@riverpod
LocationService locationService(Ref ref) => const GeolocatorLocationService();
