// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

User _$UserFromJson(Map<String, dynamic> json) => User(
      id: json['id'] as int,
      name: json['name'] as String?,
      surname: json['surname'] as String?,
      email: json['email'] as String,
      telegram: json['telegram'] as String?,
      avatarPath: json['avatar_path'] as String?,
      role: json['role'] as String?,
      city: json['city'] as String?,
      phone: json['phone_number'] as String?,
    );

Map<String, dynamic> _$UserToJson(User instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'surname': instance.surname,
      'email': instance.email,
      'city': instance.city,
      'phone_number': instance.phone,
      'telegram': instance.telegram,
      'avatar_path': instance.avatarPath,
      'role': instance.role,
    };
