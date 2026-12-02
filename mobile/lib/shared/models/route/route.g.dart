// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'route.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RouteModel _$RouteModelFromJson(Map<String, dynamic> json) => RouteModel(
      id: json['id'] as int,
      userId: json['user_id'] as int,
      cityId: json['city_id'] as int,
      oneDayRoutes: (json['one_day_routes'] as List<dynamic>)
          .map((e) => OneDayRoute.fromJson(e as Map<String, dynamic>))
          .toList(),
      createdAt: json['created_date'] == null
          ? null
          : DateTime.parse(json['created_date'] as String),
      cityName: json['city_name'] as String,
    );

Map<String, dynamic> _$RouteModelToJson(RouteModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'city_id': instance.cityId,
      'city_name': instance.cityName,
      'created_date': instance.createdAt?.toIso8601String(),
      'one_day_routes': instance.oneDayRoutes,
    };
