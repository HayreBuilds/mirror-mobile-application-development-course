import 'dart:convert';

import 'package:campus_companion/core/network/app_exception.dart';
import 'package:campus_companion/features/events/data/dto/event_dto.dart';
import 'package:campus_companion/features/events/data/rest_events_repository.dart';
import 'package:campus_companion/features/events/domain/event.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fake_http_adapter.dart';

void main() {
  late Dio dio;
  late RestEventsRepository repo;

  final e1 = {
    'id': 'e1',
    'title': 'Flutter study group',
    'start': '2026-10-14T16:00:00.000',
    'venue': 'technology',
    'description': 'Layouts.',
    'isFree': true,
  };

  Map<String, Object?> page(
    List<Object?> items, {
    int total = -1,
    int pageNo = 1,
  }) => {
    'items': items,
    'page': pageNo,
    'limit': 100,
    'total': total < 0 ? items.length : total,
  };

  FakeHttpAdapter install(
    Future<FakeResponse> Function(RequestOptions) handler,
  ) {
    final adapter = FakeHttpAdapter(handler);
    dio.httpClientAdapter = adapter;
    return adapter;
  }

  setUp(() {
    dio = Dio(
      BaseOptions(
        baseUrl: 'http://test',
        receiveTimeout: const Duration(milliseconds: 200),
      ),
    );
    repo = RestEventsRepository(dio);
  });

  group('fetchAll', () {
    test('maps the DTO page to domain events', () async {
      final adapter = install((_) async => FakeResponse.json(200, page([e1])));

      final events = await repo.fetchAll();

      expect(events.single.id, 'e1');
      expect(events.single.venue, Venue.technology);
      expect(events.single.start, DateTime(2026, 10, 14, 16));
      expect(adapter.requests.single.path, '/events');
      expect(adapter.requests.single.queryParameters, {
        'page': 1,
        'limit': 100,
      });
    });

    test('follows pages until total is reached', () async {
      final adapter = install((req) async {
        final p = req.queryParameters['page'];
        return FakeResponse.json(
          200,
          page(
            [
              if (p == 1) e1 else {...e1, 'id': 'e2'},
            ],
            total: 2,
            pageNo: p as int,
          ),
        );
      });

      final events = await repo.fetchAll();

      expect(events.map((e) => e.id), ['e1', 'e2']);
      expect(adapter.requests.length, 2);
    });

    test('a 500 becomes ServerException with the server message', () async {
      install(
        (_) async => FakeResponse.json(500, {
          'error': 'Simulated server failure',
          'status': 500,
        }),
      );

      await expectLater(
        repo.fetchAll,
        throwsA(
          isA<ServerException>().having(
            (e) => e.message,
            'message',
            'Simulated server failure',
          ),
        ),
      );
    });

    test('a 422 becomes ValidationException with the server message', () async {
      install(
        (_) async => FakeResponse.json(422, {
          'error': 'limit must be a number',
          'status': 422,
        }),
      );

      await expectLater(
        repo.fetchAll,
        throwsA(
          isA<ValidationException>().having(
            (e) => e.message,
            'message',
            'limit must be a number',
          ),
        ),
      );
    });

    test('a timeout becomes NetworkException', () async {
      // dio raises timeouts itself; the fake adapter reproduces that by
      // throwing the same exception type the real adapter would.
      install(
        (req) async => throw DioException.receiveTimeout(
          timeout: const Duration(milliseconds: 200),
          requestOptions: req,
        ),
      );

      await expectLater(repo.fetchAll, throwsA(isA<NetworkException>()));
    });

    test('an unknown venue becomes ParseException', () async {
      install(
        (_) async => FakeResponse.json(
          200,
          page([
            {...e1, 'venue': 'moon'},
          ]),
        ),
      );

      await expectLater(repo.fetchAll, throwsA(isA<ParseException>()));
    });

    test('a field of the wrong type becomes ParseException', () async {
      install(
        (_) async => FakeResponse.json(
          200,
          page([
            {...e1, 'isFree': 'yes'},
          ]),
        ),
      );

      await expectLater(repo.fetchAll, throwsA(isA<ParseException>()));
    });
  });

  group('fetchById', () {
    test('returns the event', () async {
      install((_) async => FakeResponse.json(200, e1));
      expect((await repo.fetchById('e1'))?.title, 'Flutter study group');
    });

    test('returns null for 404 instead of throwing', () async {
      install(
        (_) async => FakeResponse.json(404, {
          'error': 'Event x not found',
          'status': 404,
        }),
      );
      expect(await repo.fetchById('x'), isNull);
    });
  });

  group('create', () {
    final draft = Event(
      id: '',
      title: 'New',
      start: DateTime(2026, 11, 1, 10),
      venue: Venue.online,
    );

    test('POSTs the DTO without an id and returns the server copy', () async {
      final adapter = install((req) async {
        final body = req.data as Map<String, dynamic>;
        return FakeResponse.json(201, {...body, 'id': 'e9'});
      });

      final created = await repo.create(draft);

      expect(created.id, 'e9');
      final sent = adapter.requests.single;
      expect(sent.method, 'POST');
      expect(sent.path, '/events');
      expect((sent.data as Map).containsKey('id'), isFalse);
      expect((sent.data as Map)['start'], '2026-11-01T10:00:00.000');
    });

    test('a 422 becomes ValidationException', () async {
      install(
        (_) async => FakeResponse.json(422, {
          'error': 'title is required',
          'status': 422,
        }),
      );

      await expectLater(
        () => repo.create(draft),
        throwsA(
          isA<ValidationException>().having(
            (e) => e.message,
            'message',
            'title is required',
          ),
        ),
      );
    });
  });

  test('delete sends DELETE /events/{id}', () async {
    final adapter = install((_) async => const FakeResponse(204, ''));

    await repo.delete('e1');

    expect(adapter.requests.single.method, 'DELETE');
    expect(adapter.requests.single.path, '/events/e1');
  });

  test('the DTO round-trips through JSON', () {
    final event = Event(
      id: 'e1',
      title: 'T',
      start: DateTime(2026, 1, 2, 3),
      venue: Venue.online,
    );
    final text = jsonEncode(EventDto.fromDomain(event).toJson());
    final back = EventDto.fromJson(jsonDecode(text) as Map<String, dynamic>)
        .toDomain();
    expect(back, event);
  });
}
