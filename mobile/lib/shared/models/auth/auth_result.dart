import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'auth_result.g.dart';

@JsonSerializable()
class AuthResult extends Equatable {
  @JsonKey(name: 'access_token')
  final String accessToken;

  const AuthResult({required this.accessToken});

  factory AuthResult.fromJson(Map<String, dynamic> json) =>
      _$AuthResultFromJson(json);

  Map<String, dynamic> toJson() => _$AuthResultToJson(this);

  @override
  List<Object?> get props => [accessToken];
}
