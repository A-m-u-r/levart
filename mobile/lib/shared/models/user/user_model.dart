import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'user_model.g.dart';

@JsonSerializable()
class User extends Equatable {
  final int id;
  final String? name;
  final String? surname;
  final String email;
  final String? city;

  @JsonKey(name: 'phone_number')
  final String? phone;
  final String? telegram;
  @JsonKey(name: 'avatar_path')
  final String? avatarPath;
  final String? role;

  const User(
      {required this.id,
      this.name,
      this.surname,
      required this.email,
      this.telegram,
      this.avatarPath,
      this.role,
      this.city,
      this.phone});

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);

  Map<String, dynamic> toJson() => _$UserToJson(this);

  static List<User> toList(List<dynamic> json) {
    return json.map((e) => User.fromJson(e)).toList();
  }

  User copyWith({
    int? id,
    String? name,
    String? surnname,
    String? email,
    String? telegram,
    String? avatarPath,
    String? role,
    String? city,
    String? phone,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      surname: surnname ?? surname,
      email: email ?? this.email,
      telegram: telegram ?? this.telegram,
      avatarPath: avatarPath ?? this.avatarPath,
      role: role ?? this.role,
      city: city ?? this.city,
      phone: phone ?? this.phone,
    );
  }

  @override
  List<Object?> get props =>
      [id, name, surname, email, telegram, avatarPath, role, city, phone];
}
