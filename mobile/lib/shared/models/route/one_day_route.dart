import 'package:equatable/equatable.dart';
import 'package:first/shared/models/models.dart';
import 'package:json_annotation/json_annotation.dart';

part 'one_day_route.g.dart';

@JsonSerializable()
class OneDayRoute extends Equatable {
  final int id;
  final int day;
  final List<PlaceBrief> places;

  const OneDayRoute(
      {required this.id, required this.day, required this.places});

  factory OneDayRoute.fromJson(Map<String, dynamic> json) =>
      _$OneDayRouteFromJson(json);

  Map<String, dynamic> toJson() => _$OneDayRouteToJson(this);

  static List<OneDayRoute> parseList(List<dynamic> json) =>
      json.map((e) => OneDayRoute.fromJson(e)).toList();

  @override
  List<Object?> get props => [id, day, places];
}
