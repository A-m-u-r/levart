// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'address.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Address _$AddressFromJson(Map<String, dynamic> json) => Address(
      id: json['id'] as int,
      postalCode: json['postal_code'] as int?,
      locality: json['locality'] as String?,
      country: json['country'] as String,
      province: json['province'] as String,
      street: json['street'] as String?,
    );

Map<String, dynamic> _$AddressToJson(Address instance) => <String, dynamic>{
      'id': instance.id,
      'postal_code': instance.postalCode,
      'locality': instance.locality,
      'country': instance.country,
      'province': instance.province,
      'street': instance.street,
    };
