// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'place_full_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlaceFull _$PlaceFullFromJson(Map<String, dynamic> json) => PlaceFull(
      id: json['id'] as int,
      name: json['name'] as String,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      rating: (json['rating'] as num?)?.toDouble(),
      description: json['description'] as String?,
      mainImage: json['mainImage'] as String?,
      images:
          (json['images'] as List<dynamic>?)?.map((e) => e as String).toList(),
      district: json['district'] as String,
      street: json['street'] as String?,
      house: json['house'] as String?,
    );

Map<String, dynamic> _$PlaceFullToJson(PlaceFull instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'rating': instance.rating,
      'description': instance.description,
      'mainImage': instance.mainImage,
      'images': instance.images,
      'district': instance.district,
      'street': instance.street,
      'house': instance.house,
    };
