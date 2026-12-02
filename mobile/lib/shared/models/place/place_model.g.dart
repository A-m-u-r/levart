// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'place_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Place _$PlaceFromJson(Map<String, dynamic> json) => Place(
      id: json['id'] as int,
      placeName: json['place_name'] as String,
      address: Address.fromJson(json['address'] as Map<String, dynamic>),
      photos: (json['photos'] as List<dynamic>)
          .map((e) => Photo.fromJson(e as Map<String, dynamic>))
          .toList(),
      coordinate: json['coordinate'] == null
          ? null
          : Coordinates.fromJson(json['coordinate'] as Map<String, dynamic>),
      descriptionPlace: json['description'] == null
          ? null
          : DescriptionPlace.fromJson(
              json['description'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$PlaceToJson(Place instance) => <String, dynamic>{
      'id': instance.id,
      'place_name': instance.placeName,
      'address': instance.address,
      'photos': instance.photos,
      'coordinate': instance.coordinate,
      'description': instance.descriptionPlace,
    };
