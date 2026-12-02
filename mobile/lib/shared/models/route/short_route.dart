import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'short_route.g.dart';

@JsonSerializable()
class ShortRoute extends Equatable {
  final int id;
  @JsonKey(name: 'city_name')
  final String cityName;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  final String? background;


  const ShortRoute({required this.id, required this.cityName, this.background, this.createdAt});

  factory ShortRoute.fromJson(Map<String, dynamic> json) =>
      _$ShortRouteFromJson(json);

  Map<String, dynamic> toJson() => _$ShortRouteToJson(this);

  static List<ShortRoute> toList(List<dynamic> json) =>
      json.map((e) => ShortRoute.fromJson(e)).toList();

  @override
  List<Object?> get props => [id, cityName, createdAt, background];
}
