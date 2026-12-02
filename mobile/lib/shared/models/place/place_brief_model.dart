import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'place_brief_model.g.dart';

@JsonSerializable()
class PlaceBrief extends Equatable {
  final int id;
  final String name;
  final double? latitude;
  final double? longitude;
  final double? rating;
  final String? description;
  @JsonKey(name: 'main_image')
  final String? mainImage;
  //final List<String?>? images;


  const PlaceBrief({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.rating,
    required this.description,
    //required this.images,
    required this.mainImage
  });

  factory PlaceBrief.fromJson(Map<String, dynamic> json) {
    final images = json['images'] as List<dynamic>?;
    return _$PlaceBriefFromJson({
      ...json,
      'id': json['id'] ?? json['place_id'],
      'name': json['name'] ?? json['place_name'],
      'main_image': json['main_image'] ??
          (images != null && images.isNotEmpty ? images.first : null),
    });
  }

  Map<String, dynamic> toJson() => {
        'place_id': id,
        'place_name': name,
        'latitude': latitude,
        'longitude': longitude,
        'rating': rating,
        'description': description,
        'images': mainImage == null ? null : [mainImage],
      };

  static List<PlaceBrief> toList(List<dynamic> json) =>
      json.map((e) => PlaceBrief.fromJson(e)).toList();

  PlaceBrief copyWith({
    int? placeId,
    String? placeName,
    double? latitude,
    double? longitude,
    double? rating,
    String? description,
    //List<String?>? images,
    String? mainImage
  }) {
    return PlaceBrief(
      id: placeId ?? id,
      name: placeName ?? name,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      rating: rating ?? this.rating,
      description: description ?? this.description,
      //images: images ?? this.images,
      mainImage: mainImage ?? this.mainImage
    );
  }

  @override
  List<Object?> get props =>
      [id, name, latitude, longitude, rating, description, mainImage];
}
