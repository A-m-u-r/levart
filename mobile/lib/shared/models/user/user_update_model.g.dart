// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_update_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserUpdate _$UserUpdateFromJson(Map<String, dynamic> json) => UserUpdate(
      name: json['name'] as String?,
      surname: json['surname'] as String?,
      city: json['city'] as String?,
      phone: json['phone_number'] as String?,
    );

Map<String, dynamic> _$UserUpdateToJson(UserUpdate instance) =>
    <String, dynamic>{
      'name': instance.name,
      'surname': instance.surname,
      'city': instance.city,
      'phone_number': instance.phone,
    };
