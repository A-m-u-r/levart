import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'city.g.dart';

@JsonSerializable()
class City extends Equatable {
  final int id;
  final String name;
  @JsonKey(name: 'background_path')
  final String backgroundPath;
  final String description;

  const City({
    required this.id,
    required this.name,
    required this.description,
    required this.backgroundPath,
  });

  factory City.fromJson(Map<String, dynamic> json) => _$CityFromJson(json);

  Map<String, dynamic> toJson() => _$CityToJson(this);

  static List<City> parseList(List<dynamic> json) =>
      json.map((e) => City.fromJson(e)).toList();

  @override
  List<Object?> get props => [id, name, description];
}
