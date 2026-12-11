import 'package:dio/dio.dart';

import '../../../core/network/app_exception.dart';
import '../domain/event.dart';
import 'dto/event_dto.dart';
import 'events_repository.dart';

/// Talks to the campus_backend REST API.
///
/// Every public method: call dio → map DTOs to domain → convert failures
/// to AppException. The rest of the app sees only Events and
/// AppExceptions.
class RestEventsRepository implements EventsRepository {
  RestEventsRepository(this._dio);

  final Dio _dio;

  static const _pageSize = 100;

  @override
  Future<List<Event>> fetchAll() => _guard(() async {
    // Follow the pages until we have everything. The backend caps
    // `limit` at 100, so most feeds fit in one request.
    final events = <Event>[];
    var page = 1;
    while (true) {
      final response = await _dio.get<Map<String, dynamic>>(
        '/events',
        queryParameters: {'page': page, 'limit': _pageSize},
      );
      final pageDto = EventPageDto.fromJson(_body(response));
      events.addAll(pageDto.items.map((d) => d.toDomain()));
      if (events.length >= pageDto.total || pageDto.items.isEmpty) break;
      page++;
    }
    return events;
  });

  @override
  Future<Event?> fetchById(String id) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/events/$id');
      return EventDto.fromJson(_body(response)).toDomain();
    } on NotFoundException {
      return null; // "not found" is a normal answer for this method
    } on DioException catch (e) {
      final mapped = AppException.fromDio(e);
      if (mapped is NotFoundException) return null;
      throw mapped;
    } on FormatException catch (e) {
      throw ParseException(e.message);
    }
  }

  @override
  Future<Event> create(Event event) => _guard(() async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/events',
      data: EventDto.fromDomain(event).toJson()..remove('id'),
    );
    return EventDto.fromJson(_body(response)).toDomain();
  });

  @override
  Future<Event> update(Event event) => _guard(() async {
    final response = await _dio.put<Map<String, dynamic>>(
      '/events/${event.id}',
      data: EventDto.fromDomain(event).toJson()..remove('id'),
    );
    return EventDto.fromJson(_body(response)).toDomain();
  });

  @override
  Future<void> delete(String id) => _guard(() async {
    await _dio.delete<void>('/events/$id');
  });

  /// Runs [action], translating dio and parsing failures.
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DioException catch (e) {
      throw AppException.fromDio(e);
    } on FormatException catch (e) {
      throw ParseException(e.message);
    } on TypeError catch (e) {
      // A field with the wrong JSON type (e.g. "isFree": "yes").
      throw ParseException('Unexpected response shape: $e');
    }
  }

  static Map<String, dynamic> _body(Response<Map<String, dynamic>> response) {
    final data = response.data;
    if (data == null) throw const FormatException('Empty response body');
    return data;
  }
}
