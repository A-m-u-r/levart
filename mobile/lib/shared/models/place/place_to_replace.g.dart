// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'place_to_replace.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlaceToReplace _$PlaceToReplaceFromJson(Map<String, dynamic> json) =>
    PlaceToReplace(
      routeId: json['route_id'] as int,
      cityId: json['city_id'] as int,
      oneDayRouteId: json['one_day_route_id'] as int,
      placeId: json['place_id'] as int,
    );

Map<String, dynamic> _$PlaceToReplaceToJson(PlaceToReplace instance) =>
    <String, dynamic>{
      'place_id': instance.placeId,
      'city_id': instance.cityId,
      'one_day_route_id': instance.oneDayRouteId,
      'route_id': instance.routeId,
    };
