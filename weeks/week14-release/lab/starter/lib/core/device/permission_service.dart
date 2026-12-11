import 'package:permission_handler/permission_handler.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'permission_service.g.dart';

/// The app's view of a permission request. The plugin has more states;
/// these three are what the UI must handle differently.
enum PermissionOutcome {
  /// The user allowed it (now or earlier).
  granted,

  /// The user said no this time. Asking again later is acceptable.
  denied,

  /// The user said "never ask again", or a policy blocks it. The only
  /// way forward is the system settings screen.
  permanentlyDenied,
}

/// Thrown by a device service when a permission is permanently denied.
///
/// It is not an `AppException` on purpose: showing the message is not
/// enough. Asking again does nothing, so the screen must offer to open
/// the system settings ([PermissionService.openSettings]).
class PermissionBlockedException implements Exception {
  const PermissionBlockedException(this.message);

  /// A short sentence for the user.
  final String message;

  @override
  String toString() => 'PermissionBlockedException: $message';
}

/// Wraps permission_handler so the rest of the app does not depend on it
/// and so tests can replace it.
abstract interface class PermissionService {
  Future<PermissionOutcome> request(Permission permission);
  Future<bool> openSettings();
}

class PluginPermissionService implements PermissionService {
  const PluginPermissionService();

  @override
  Future<PermissionOutcome> request(Permission permission) async {
    // Asking when the permission is already granted returns immediately;
    // there is no need to check first.
    final status = await permission.request();
    if (status.isGranted || status.isLimited) return PermissionOutcome.granted;
    if (status.isPermanentlyDenied || status.isRestricted) {
      return PermissionOutcome.permanentlyDenied;
    }
    return PermissionOutcome.denied;
  }

  @override
  Future<bool> openSettings() => openAppSettings();
}

@riverpod
PermissionService permissionService(Ref ref) => const PluginPermissionService();
