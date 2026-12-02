import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'country.g.dart';

@JsonSerializable()
class Country extends Equatable {
  final int id;
  final String title;
  final String image;
  final bool isActive;

  const Country(
      {required this.id,
      required this.title,
      required this.image,
      required this.isActive});

  factory Country.fromJson(Map<String, dynamic> json) =>
      _$CountryFromJson(json);

  Map<String, dynamic> toJson() => _$CountryToJson(this);

  static List<Country> parseList(List<dynamic> json) =>
      json.map((e) => Country.fromJson(e)).toList();

  @override
  List<Object?> get props => [id, title, isActive];
}
