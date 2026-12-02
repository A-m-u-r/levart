// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'short_route.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ShortRoute _$ShortRouteFromJson(Map<String, dynamic> json) => ShortRoute(
      id: json['id'] as int,
      cityName: json['city_name'] as String,
      background: json['background'] as String?,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$ShortRouteToJson(ShortRoute instance) =>
    <String, dynamic>{
      'id': instance.id,
      'city_name': instance.cityName,
      'created_at': instance.createdAt?.toIso8601String(),
      'background': instance.background,
    };
