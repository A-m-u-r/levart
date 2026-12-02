// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'preview_ready_route.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PreviewReadyRoute _$PreviewReadyRouteFromJson(Map<String, dynamic> json) =>
    PreviewReadyRoute(
      id: json['id'] as int,
      title: json['title'] as String,
      rating: (json['rating'] as num).toDouble(),
    );

Map<String, dynamic> _$PreviewReadyRouteToJson(PreviewReadyRoute instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'rating': instance.rating,
    };
