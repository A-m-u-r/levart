import 'package:equatable/equatable.dart';
import 'package:first/shared/models/route/one_day_route.dart';
import 'package:json_annotation/json_annotation.dart';

part 'route.g.dart';

@JsonSerializable()
class RouteModel extends Equatable {
  final int id;
  @JsonKey(name: 'user_id')
  final int userId;
  @JsonKey(name: 'city_id')
  final int cityId;
  @JsonKey(name: 'city_name')
  final String cityName;
  @JsonKey(name: 'created_date')
  final DateTime? createdAt;
  @JsonKey(name: 'one_day_routes')
  final List<OneDayRoute> oneDayRoutes;

  const RouteModel(
      {required this.id,
      required this.userId,
      required this.cityId,
      required this.oneDayRoutes,
      this.createdAt,
      required this.cityName});

  factory RouteModel.fromJson(Map<String, dynamic> json) =>
      _$RouteModelFromJson(json);

  Map<String, dynamic> toJson() => _$RouteModelToJson(this);

  static List<RouteModel> toList(List<dynamic> json) {
    return json.map((e) => RouteModel.fromJson(e)).toList();
  }

  RouteModel copyWith({
    int? id,
    int? userId,
    int? cityId,
    List<OneDayRoute>? oneDayRoutes,
    String? cityName,
    DateTime? createdAt,
  }) {
    return RouteModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      cityId: cityId ?? this.cityId,
      oneDayRoutes: oneDayRoutes ?? this.oneDayRoutes,
      cityName: cityName ?? this.cityName,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, userId, cityId, oneDayRoutes];
}
