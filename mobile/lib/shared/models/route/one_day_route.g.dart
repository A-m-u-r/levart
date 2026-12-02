// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'one_day_route.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OneDayRoute _$OneDayRouteFromJson(Map<String, dynamic> json) => OneDayRoute(
      id: json['id'] as int,
      day: json['day'] as int,
      places: (json['places'] as List<dynamic>)
          .map((e) => PlaceBrief.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$OneDayRouteToJson(OneDayRoute instance) =>
    <String, dynamic>{
      'id': instance.id,
      'day': instance.day,
      'places': instance.places,
    };
