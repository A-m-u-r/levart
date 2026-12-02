import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'description_place.g.dart';

@JsonSerializable()
class DescriptionPlace extends Equatable {
  @JsonKey(name: 'desc_text')
  final String descText;

  const DescriptionPlace({required this.descText});

  factory DescriptionPlace.fromJson(Map<String, dynamic> json) =>
      _$DescriptionPlaceFromJson(json);

  Map<String, dynamic> toJson() => _$DescriptionPlaceToJson(this);

  static List<DescriptionPlace> parseList(List<dynamic> json) =>
      json.map((e) => DescriptionPlace.fromJson(e)).toList();

  @override
  List<Object?> get props => [descText];
}
