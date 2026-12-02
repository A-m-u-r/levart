// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'place_update_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlaceUpdateResponse _$PlaceUpdateResponseFromJson(Map<String, dynamic> json) =>
    PlaceUpdateResponse(
      newPlace: PlaceBrief.fromJson(json['new_place'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$PlaceUpdateResponseToJson(
        PlaceUpdateResponse instance) =>
    <String, dynamic>{
      'new_place': instance.newPlace,
    };
