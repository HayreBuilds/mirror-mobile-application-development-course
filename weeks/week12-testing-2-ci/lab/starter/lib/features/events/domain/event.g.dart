// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Event _$EventFromJson(Map<String, dynamic> json) => _Event(
  id: json['id'] as String,
  title: json['title'] as String,
  start: DateTime.parse(json['start'] as String),
  venue: $enumDecode(_$VenueEnumMap, json['venue']),
  description: json['description'] as String? ?? '',
  isFree: json['isFree'] as bool? ?? true,
);

Map<String, dynamic> _$EventToJson(_Event instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'start': instance.start.toIso8601String(),
  'venue': _$VenueEnumMap[instance.venue]!,
  'description': instance.description,
  'isFree': instance.isFree,
};

const _$VenueEnumMap = {
  Venue.mainCampus: 'mainCampus',
  Venue.scienceFaculty: 'scienceFaculty',
  Venue.technology: 'technology',
  Venue.online: 'online',
};
