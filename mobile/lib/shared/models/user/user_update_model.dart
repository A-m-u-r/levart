import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'user_update_model.g.dart';

@JsonSerializable()
class UserUpdate extends Equatable {
  final String? name;
  final String? surname;
  final String? city;
  @JsonKey(name: 'phone_number')
  final String? phone;

  const UserUpdate({this.name, this.surname, this.city, this.phone});

  factory UserUpdate.fromJson(Map<String, dynamic> json) =>
      _$UserUpdateFromJson(json);

  Map<String, dynamic> toJson() => _$UserUpdateToJson(this);

  UserUpdate copyWith(
      {String? name, String? surname, String? city, String? phone}) {
    return UserUpdate(
      name: name ?? this.name,
      surname: surname ?? this.surname,
      city: city ?? this.city,
      phone: phone ?? this.phone,
    );
  }

  @override
  List<Object?> get props => [name, surname, city, phone];
}
