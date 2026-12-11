// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventDto _$EventDtoFromJson(Map<String, dynamic> json) => EventDto(
  id: json['id'] as String,
  title: json['title'] as String,
  start: json['start'] as String,
  venue: json['venue'] as String,
  description: json['description'] as String? ?? '',
  isFree: json['isFree'] as bool? ?? true,
);

Map<String, dynamic> _$EventDtoToJson(EventDto instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'start': instance.start,
  'venue': instance.venue,
  'description': instance.description,
  'isFree': instance.isFree,
};

EventPageDto _$EventPageDtoFromJson(Map<String, dynamic> json) => EventPageDto(
  items: (json['items'] as List<dynamic>)
      .map((e) => EventDto.fromJson(e as Map<String, dynamic>))
      .toList(),
  page: (json['page'] as num).toInt(),
  limit: (json['limit'] as num).toInt(),
  total: (json['total'] as num).toInt(),
);

Map<String, dynamic> _$EventPageDtoToJson(EventPageDto instance) =>
    <String, dynamic>{
      'items': instance.items,
      'page': instance.page,
      'limit': instance.limit,
      'total': instance.total,
    };
