// Week 9 lecture example: a small client for a study-room booking API.
//
// It is NOT part of Campus Companion and it is not carried forward to
// later weeks. The notes and slides show this code; the lab asks you to
// write the same kinds of parts for the events API, which has different
// paths, fields, status codes and error cases.
//
// The booking API does not exist in backend/; the tests in
// test/exercises/lecture_networking_test.dart play the server with the
// FakeHttpAdapter from test/fake_http_adapter.dart.

import 'package:dio/dio.dart';

/// A study room, as the app uses it.
class Room {
  const Room({required this.id, required this.name, required this.seats});

  final String id;
  final String name;
  final int seats;
}

/// A booking the server has confirmed.
class Booking {
  const Booking({required this.id, required this.roomId, required this.start});

  final String id;
  final String roomId;
  final DateTime start;
}

/// The wire shape of a room:
/// `{"room_id": "r1", "room_name": "Library, floor 2", "seats": 6}`.
class RoomDto {
  const RoomDto({required this.id, required this.name, required this.seats});

  factory RoomDto.fromJson(Map<String, dynamic> json) => RoomDto(
    id: json['room_id'] as String,
    name: json['room_name'] as String,
    seats: json['seats'] as int,
  );

  final String id;
  final String name;
  final int seats;

  /// Checks the values the app cannot use, instead of trusting the server.
  Room toDomain() {
    if (seats < 1) {
      throw FormatException('A room needs at least one seat, got $seats');
    }
    return Room(id: id, name: name, seats: seats);
  }
}

/// Failures the booking screens can show. Sealed: a `switch` over a
/// BookingFailure must handle every case.
sealed class BookingFailure implements Exception {
  const BookingFailure(this.message);

  /// A short sentence for a person, not for a log file.
  final String message;

  /// Turns dio's exception into one of the cases below.
  static BookingFailure fromDio(DioException e) => switch (e.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout => const BookingOffline(
      'The booking service did not answer in time',
    ),
    DioExceptionType.connectionError => const BookingOffline(
      'Cannot reach the booking service',
    ),
    DioExceptionType.badResponse => _fromResponse(e.response),
    _ => BookingOffline(e.message ?? 'Network problem'),
  };

  static BookingFailure _fromResponse(Response<Object?>? response) {
    final status = response?.statusCode ?? 0;
    final body = response?.data;
    // This API puts its explanation in "detail" (the events API uses
    // "error"). Read the contract before you write the mapping.
    final detail = body is Map ? body['detail'] as String? : null;
    return switch (status) {
      409 => RoomTaken(detail ?? 'The room is already booked at that time'),
      401 || 403 => NotSignedIn(detail ?? 'Sign in to book a room'),
      _ => BookingServerError(
        status,
        detail ?? 'Booking service error $status',
      ),
    };
  }
}

/// No connection, or no answer in time. Trying again may help.
final class BookingOffline extends BookingFailure {
  const BookingOffline(super.message);
}

/// 409: somebody else booked the room first. Trying again will not help.
final class RoomTaken extends BookingFailure {
  const RoomTaken(super.message);
}

/// 401 or 403.
final class NotSignedIn extends BookingFailure {
  const NotSignedIn(super.message);
}

/// Any other status, usually 5xx.
final class BookingServerError extends BookingFailure {
  const BookingServerError(this.statusCode, super.message);
  final int statusCode;
}

/// The response did not have the shape the app expects.
final class BadRoomData extends BookingFailure {
  const BadRoomData(super.message);
}

/// What a screen shows for each failure. Because BookingFailure is
/// sealed, adding a new case makes this switch stop compiling until the
/// new case is handled.
String describeFailure(BookingFailure failure) => switch (failure) {
  RoomTaken() => 'Choose another time. ${failure.message}',
  BookingOffline() => 'Not booked. Check the connection and try again.',
  NotSignedIn() => failure.message,
  BookingServerError() ||
  BadRoomData() => 'Something went wrong: ${failure.message}',
};

/// Talks to the booking API. Every public method runs inside [_run], so
/// callers see only rooms, bookings and BookingFailures, never dio.
class RoomsClient {
  RoomsClient(this._dio);

  final Dio _dio;

  /// GET /rooms → `{"rooms": [ ...room... ]}`. One request: this API has
  /// no pages.
  Future<List<Room>> fetchRooms() => _run(() async {
    final response = await _dio.get<Map<String, dynamic>>('/rooms');
    final items = response.data?['rooms'];
    if (items is! List) {
      throw const FormatException('Expected "rooms" to be a list');
    }
    return [
      for (final item in items)
        RoomDto.fromJson(item as Map<String, dynamic>).toDomain(),
    ];
  });

  /// POST /bookings with `{"room_id": ..., "start": ...}` → 201 with
  /// `{"booking_id": ..., "start": ...}`. The server chooses the id.
  Future<Booking> book(String roomId, DateTime start) => _run(() async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/bookings',
      data: {'room_id': roomId, 'start': start.toIso8601String()},
    );
    final data = response.data;
    if (data == null) throw const FormatException('Empty response body');
    return Booking(
      id: data['booking_id'] as String,
      roomId: roomId,
      start: DateTime.parse(data['start'] as String),
    );
  });

  Future<T> _run<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      throw BookingFailure.fromDio(e);
    } on FormatException catch (e) {
      throw BadRoomData(e.message);
    } on TypeError catch (e) {
      // A field with the wrong JSON type, such as "seats": "six".
      throw BadRoomData('Unexpected response shape: $e');
    }
  }
}
