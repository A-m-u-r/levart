import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'place_to_replace.g.dart';

@JsonSerializable()
class PlaceToReplace extends Equatable {
  @JsonKey(name: 'place_id')
  final int placeId;
  @JsonKey(name: 'city_id')
  final int cityId;
  @JsonKey(name: 'one_day_route_id')
  final int oneDayRouteId;
  @JsonKey(name: 'route_id')
  final int routeId;

  const PlaceToReplace({
    required this.routeId,
    required this.cityId,
    required this.oneDayRouteId,
    required this.placeId,
  });

  factory PlaceToReplace.fromJson(Map<String, dynamic> json) =>
      _$PlaceToReplaceFromJson(json);

  Map<String, dynamic> toJson() => _$PlaceToReplaceToJson(this);

  static List<PlaceToReplace> toList(List<dynamic> json) =>
      json.map((e) => PlaceToReplace.fromJson(e)).toList();

  PlaceToReplace copyWith({
    int? placeId,
    int? cityId,
    int? oneDayRouteId,
    int? routeId,
  }) {
    return PlaceToReplace(
      placeId: placeId ?? this.placeId,
      cityId: cityId ?? this.cityId,
      oneDayRouteId: oneDayRouteId ?? this.oneDayRouteId,
      routeId: routeId ?? this.routeId,
    );
  }

  @override
  List<Object?> get props => [placeId, cityId, oneDayRouteId, routeId];
}
