// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'place_brief_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlaceBrief _$PlaceBriefFromJson(Map<String, dynamic> json) => PlaceBrief(
      id: json['id'] as int,
      name: json['name'] as String,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      rating: (json['rating'] as num?)?.toDouble(),
      description: json['description'] as String?,
      mainImage: json['main_image'] as String?,
    );

Map<String, dynamic> _$PlaceBriefToJson(PlaceBrief instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'rating': instance.rating,
      'description': instance.description,
      'main_image': instance.mainImage,
    };
