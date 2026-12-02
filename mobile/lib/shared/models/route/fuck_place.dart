import 'package:equatable/equatable.dart';
import 'package:first/shared/models/models.dart';
import 'package:json_annotation/json_annotation.dart';

part 'fuck_place.g.dart';

@JsonSerializable()
class FuckPlace extends Equatable {
  final int id;
  @JsonKey(name: 'is_replaced')
  final bool isReplaced;

  final Place place;

  const FuckPlace(
      {required this.id, required this.isReplaced, required this.place});

  factory FuckPlace.fromJson(Map<String, dynamic> json) =>
      _$FuckPlaceFromJson(json);

  Map<String, dynamic> toJson() => _$FuckPlaceToJson(this);

  @override
  List<Object?> get props => [id, isReplaced, place];
}
