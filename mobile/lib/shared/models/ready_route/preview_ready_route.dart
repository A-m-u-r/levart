import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import '../place/place_brief_model.dart';

part 'preview_ready_route.g.dart';

@JsonSerializable()
class PreviewReadyRoute extends Equatable {
  final int id;
  final String title;
  final double rating;
  @JsonKey(includeFromJson: false, includeToJson: false)
  final int cityId;
  @JsonKey(includeFromJson: false, includeToJson: false)
  final String cityName;
  @JsonKey(includeFromJson: false, includeToJson: false)
  final String orderingNote;
  @JsonKey(includeFromJson: false, includeToJson: false)
  final List<PlaceBrief> places;

  const PreviewReadyRoute({
    required this.id,
    required this.title,
    required this.rating,
    this.cityId = 0,
    this.cityName = '',
    this.orderingNote = '',
    this.places = const [],
  });

  factory PreviewReadyRoute.fromApi(
          Map<String, dynamic> city, Map<String, dynamic> template) =>
      PreviewReadyRoute(
        id: template['template_id'] as int,
        title: template['name'] as String,
        rating: 0,
        cityId: city['city_id'] as int,
        cityName: city['city_name'] as String,
        orderingNote: template['ordering_note'] as String? ?? '',
        places: (template['places'] as List)
            .map((value) => PlaceBrief.fromJson(value as Map<String, dynamic>))
            .toList(),
      );

  factory PreviewReadyRoute.fromJson(Map<String, dynamic> json) =>
      _$PreviewReadyRouteFromJson(json);

  Map<String, dynamic> toJson() => _$PreviewReadyRouteToJson(this);

  static List<PreviewReadyRoute> toList(List<dynamic> json) =>
      json.map((e) => PreviewReadyRoute.fromJson(e)).toList();

  PreviewReadyRoute copyWith({
    int? id,
    String? title,
    double? rating,
  }) {
    return PreviewReadyRoute(
      id: id ?? this.id,
      title: title ?? this.title,
      rating: rating ?? this.rating,
    );
  }

  @override
  List<Object?> get props =>
      [id, title, rating, cityId, cityName, orderingNote, places];
}
