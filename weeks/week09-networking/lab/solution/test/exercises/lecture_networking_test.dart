// Tests for the week 9 lecture example (lib/exercises/lecture_networking.dart).
// The FakeHttpAdapter plays the booking server, so no network is needed.

import 'package:campus_companion/exercises/lecture_networking.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fake_http_adapter.dart';

void main() {
  late Dio dio;
  late RoomsClient client;

  FakeHttpAdapter install(
    Future<FakeResponse> Function(RequestOptions) handler,
  ) {
    final adapter = FakeHttpAdapter(handler);
    dio.httpClientAdapter = adapter;
    return adapter;
  }

  setUp(() {
    dio = Dio(BaseOptions(baseUrl: 'http://test'));
    client = RoomsClient(dio);
  });

  group('fetchRooms', () {
    test('maps the wire fields to rooms', () async {
      final adapter = install(
        (_) async => FakeResponse.json(200, {
          'rooms': [
            {'room_id': 'r1', 'room_name': 'Library, floor 2', 'seats': 6},
          ],
        }),
      );

      final rooms = await client.fetchRooms();

      expect(rooms.single.name, 'Library, floor 2');
      expect(rooms.single.seats, 6);
      expect(adapter.requests.single.path, '/rooms');
    });

    test('a room with no seats becomes BadRoomData', () async {
      install(
        (_) async => FakeResponse.json(200, {
          'rooms': [
            {'room_id': 'r1', 'room_name': 'Cupboard', 'seats': 0},
          ],
        }),
      );

      await expectLater(client.fetchRooms, throwsA(isA<BadRoomData>()));
    });

    test('a field of the wrong type becomes BadRoomData', () async {
      install(
        (_) async => FakeResponse.json(200, {
          'rooms': [
            {'room_id': 'r1', 'room_name': 'Lab', 'seats': 'six'},
          ],
        }),
      );

      await expectLater(client.fetchRooms, throwsA(isA<BadRoomData>()));
    });

    test('a 503 becomes BookingServerError with the status', () async {
      install(
        (_) async => FakeResponse.json(503, {'detail': 'Down for repairs'}),
      );

      await expectLater(
        client.fetchRooms,
        throwsA(
          isA<BookingServerError>()
              .having((e) => e.statusCode, 'statusCode', 503)
              .having((e) => e.message, 'message', 'Down for repairs'),
        ),
      );
    });

    test('a timeout becomes BookingOffline', () async {
      // The real adapter raises timeouts; the fake throws the same type.
      install(
        (req) async => throw DioException.receiveTimeout(
          timeout: const Duration(seconds: 10),
          requestOptions: req,
        ),
      );

      await expectLater(client.fetchRooms, throwsA(isA<BookingOffline>()));
    });
  });

  group('book', () {
    final start = DateTime(2026, 11, 3, 14);

    test('POSTs the room and start, and returns the server booking', () async {
      final adapter = install(
        (_) async => FakeResponse.json(201, {
          'booking_id': 'b7',
          'start': '2026-11-03T14:00:00.000',
        }),
      );

      final booking = await client.book('r1', start);

      expect(booking.id, 'b7');
      final sent = adapter.requests.single;
      expect(sent.method, 'POST');
      expect(sent.path, '/bookings');
      expect(sent.data, {'room_id': 'r1', 'start': '2026-11-03T14:00:00.000'});
    });

    test('a 409 becomes RoomTaken with the server detail', () async {
      install(
        (_) async => FakeResponse.json(409, {'detail': 'Booked until 15:00'}),
      );

      await expectLater(
        () => client.book('r1', start),
        throwsA(
          isA<RoomTaken>().having(
            (e) => e.message,
            'message',
            'Booked until 15:00',
          ),
        ),
      );
    });
  });

  test('describeFailure gives each case its own text', () {
    expect(
      describeFailure(const RoomTaken('Booked until 15:00')),
      'Choose another time. Booked until 15:00',
    );
    expect(
      describeFailure(const BookingOffline('Cannot reach the booking service')),
      startsWith('Not booked.'),
    );
    expect(describeFailure(const NotSignedIn('Sign in')), 'Sign in');
  });
}
