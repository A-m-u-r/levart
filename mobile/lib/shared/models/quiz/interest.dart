import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'interest.g.dart';

@JsonSerializable()
class Interest extends Equatable {
  final int id;
  final String name;
  final String emoji;

  const Interest(
      {required this.id, required this.name, required this.emoji});

  factory Interest.fromJson(Map<String, dynamic> json) =>
      _$InterestFromJson(json);

  Map<String, dynamic> toJson() => _$InterestToJson(this);

  static List<Interest> parseList(List<dynamic> json) =>
      json.map((e) => Interest.fromJson(e)).toList();

  @override
  List<Object?> get props => [id, name, emoji];
}
