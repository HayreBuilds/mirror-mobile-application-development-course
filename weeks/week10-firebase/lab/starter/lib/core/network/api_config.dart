/// Where the REST backend lives.
///
/// Set at build time: `flutter run --dart-define=API_URL=http://192.168.1.20:8080`.
/// The default is the address of the host machine as seen from the
/// Android emulator. On the iOS simulator use http://localhost:8080.
abstract final class ApiConfig {
  static const baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://10.0.2.2:8080',
  );

  static const connectTimeout = Duration(seconds: 5);
  static const receiveTimeout = Duration(seconds: 10);
}
