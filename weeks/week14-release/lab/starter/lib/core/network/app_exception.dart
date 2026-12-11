import 'package:dio/dio.dart';

/// Errors the UI can show. A sealed hierarchy: a `switch` over an
/// AppException must handle every case.
///
/// The data layer converts low-level failures (DioException, socket
/// errors, bad JSON) into these; the rest of the app never sees dio.
sealed class AppException implements Exception {
  const AppException(this.message);

  /// A short sentence suitable for a snackbar or an error view.
  final String message;

  @override
  String toString() => '$runtimeType: $message';

  /// Maps a DioException to the closest AppException.
  static AppException fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const NetworkException('The server took too long to respond');
      case DioExceptionType.connectionError:
        return const NetworkException('No connection to the server');
      case DioExceptionType.badResponse:
        final status = e.response?.statusCode ?? 0;
        final body = e.response?.data;
        final serverMessage = body is Map ? body['error'] as String? : null;
        if (status == 404) {
          return NotFoundException(serverMessage ?? 'Not found');
        }
        if (status == 422 || status == 400) {
          return ValidationException(serverMessage ?? 'Invalid data');
        }
        return ServerException(status, serverMessage ?? 'Server error $status');
      case DioExceptionType.cancel:
        return const NetworkException('Request cancelled');
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return NetworkException(e.message ?? 'Unexpected network error');
    }
  }
}

/// Could not reach the server, or it did not answer in time.
final class NetworkException extends AppException {
  const NetworkException(super.message);
}

/// The server answered with 5xx.
final class ServerException extends AppException {
  const ServerException(this.statusCode, super.message);
  final int statusCode;
}

/// 404.
final class NotFoundException extends AppException {
  const NotFoundException(super.message);
}

/// 400 or 422: the server rejected what we sent.
final class ValidationException extends AppException {
  const ValidationException(super.message);
}

/// The response was not in the shape we expected.
final class ParseException extends AppException {
  const ParseException(super.message);
}
