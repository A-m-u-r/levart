import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'place_full_model.g.dart';

@JsonSerializable()
class PlaceFull extends Equatable {
  final int id;
  final String name;
  final double? latitude;
  final double? longitude;
  final double? rating;
  final String? description;
  final String? mainImage;
  final List<String>? images;
  final String district;
  final String? street;
  final String? house;

  const PlaceFull({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.rating,
    required this.description,
    required this.mainImage,
    required this.images,
    required this.district,
    required this.street,
    required this.house,
  });

  factory PlaceFull.fromJson(Map<String, dynamic> json) {
    final images = json['images'] as List<dynamic>?;
    return _$PlaceFullFromJson({
      ...json,
      'id': json['id'] ?? json['place_id'],
      'name': json['name'] ?? json['place_name'],
      'district': json['district'] ?? json['locality'] ?? json['province'] ?? '',
      'mainImage': json['mainImage'] ??
          (images != null && images.isNotEmpty ? images.first : null),
    });
  }

  Map<String, dynamic> toJson() => _$PlaceFullToJson(this);

  static List<PlaceFull> parseList(List<dynamic> json) =>
      json.map((e) => PlaceFull.fromJson(e)).toList();

  @override
  List<Object?> get props => [
        id,
        name,
        latitude,
        longitude,
        rating,
        description,
        images,
        district,
        street,
        house,
        mainImage,
      ];
}
