import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'address.g.dart';

@JsonSerializable()
class Address extends Equatable {
  final int id;
  @JsonKey(name: 'postal_code')
  final int? postalCode;
  final String? locality;
  final String country;
  final String province;
  final String? street;

  const Address({
    required this.id,
    required this.postalCode,
    this.locality,
    required this.country,
    required this.province,
    required this.street,
  });

  factory Address.fromJson(Map<String, dynamic> json) =>
      _$AddressFromJson(json);

  Map<String, dynamic> toJson() => _$AddressToJson(this);

  static List<Address> toList(List<dynamic> json) {
    return json.map((e) => Address.fromJson(e)).toList();
  }

  @override
  List<Object?> get props =>
      [id, postalCode, locality, country, province, street];
}
