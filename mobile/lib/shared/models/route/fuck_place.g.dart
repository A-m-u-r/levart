// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fuck_place.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FuckPlace _$FuckPlaceFromJson(Map<String, dynamic> json) => FuckPlace(
      id: json['id'] as int,
      isReplaced: json['is_replaced'] as bool,
      place: Place.fromJson(json['place'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$FuckPlaceToJson(FuckPlace instance) => <String, dynamic>{
      'id': instance.id,
      'is_replaced': instance.isReplaced,
      'place': instance.place,
    };
