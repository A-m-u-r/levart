import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'change_password_model.g.dart';

@JsonSerializable()
class ChangePassword extends Equatable {
  @JsonKey(name: 'old_password')
  final String oldPassword;
  @JsonKey(name: 'new_password')
  final String newPassword;
  @JsonKey(name: 'new_password_again')
  final String newPasswordAgain;

  const ChangePassword(
      {required this.oldPassword,
      required this.newPassword,
      required this.newPasswordAgain});

  factory ChangePassword.fromJson(Map<String, dynamic> json) =>
      _$ChangePasswordFromJson(json);

  Map<String, dynamic> toJson() => _$ChangePasswordToJson(this);

  @override
  List<Object?> get props => [oldPassword, newPassword, newPasswordAgain];
}
