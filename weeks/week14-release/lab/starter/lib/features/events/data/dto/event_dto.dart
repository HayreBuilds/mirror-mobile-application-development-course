import 'package:json_annotation/json_annotation.dart';

import '../../domain/event.dart';

part 'event_dto.g.dart';

/// The event exactly as the API sends it.
///
/// A DTO (data transfer object) mirrors the wire format; the domain
/// [Event] mirrors what the app needs. Keeping them separate means an API
/// change (a renamed field, a different date format) touches only this
/// file and its mapping.
@JsonSerializable()
class EventDto {
  const EventDto({
    required this.id,
    required this.title,
    required this.start,
    required this.venue,
    this.description = '',
    this.isFree = true,
  });

  factory EventDto.fromJson(Map<String, dynamic> json) =>
      _$EventDtoFromJson(json);

  final String id;
  final String title;
  final String start; // ISO-8601, as the API sends it
  final String venue; // enum name on the wire
  final String description;
  final bool isFree;

  Map<String, dynamic> toJson() => _$EventDtoToJson(this);

  /// Wire → domain. Throws [FormatException] for values the app cannot
  /// represent; the repository turns that into a ParseException.
  Event toDomain() {
    final venueValue = Venue.values.where((v) => v.name == venue).firstOrNull;
    if (venueValue == null) throw FormatException('Unknown venue "$venue"');
    return Event(
      id: id,
      title: title,
      start: DateTime.parse(start),
      venue: venueValue,
      description: description,
      isFree: isFree,
    );
  }

  /// Domain → wire (for POST/PUT). The id is assigned by the server.
  static EventDto fromDomain(Event e) => EventDto(
    id: e.id,
    title: e.title,
    start: e.start.toIso8601String(),
    venue: e.venue.name,
    description: e.description,
    isFree: e.isFree,
  );
}

/// The paged list envelope: `{"items": [...], "page": 1, "limit": 20, "total": 6}`.
@JsonSerializable()
class EventPageDto {
  const EventPageDto({
    required this.items,
    required this.page,
    required this.limit,
    required this.total,
  });

  factory EventPageDto.fromJson(Map<String, dynamic> json) =>
      _$EventPageDtoFromJson(json);

  final List<EventDto> items;
  final int page;
  final int limit;
  final int total;

  Map<String, dynamic> toJson() => _$EventPageDtoToJson(this);
}
