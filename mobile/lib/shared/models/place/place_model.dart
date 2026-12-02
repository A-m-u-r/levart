import 'package:equatable/equatable.dart';
import 'package:first/shared/models/address/address.dart';
import 'package:first/shared/models/coordinates/coordinates_model.dart';
import 'package:first/shared/models/descrption_place/description_place.dart';
import 'package:first/shared/models/photo/photo.dart';
import 'package:json_annotation/json_annotation.dart';

part 'place_model.g.dart';

@JsonSerializable()
class Place extends Equatable {
  final int id;
  @JsonKey(name: 'place_name')
  final String placeName;
  final Address address;
  final List<Photo> photos;
  final Coordinates? coordinate;
  @JsonKey(name: 'description')
  final DescriptionPlace? descriptionPlace;

  const Place({
    required this.id,
    required this.placeName,
    required this.address,
    required this.photos,
    this.coordinate,
    this.descriptionPlace,
  });

  factory Place.fromJson(Map<String, dynamic> json) => _$PlaceFromJson(json);

  Map<String, dynamic> toJson() => _$PlaceToJson(this);

  static List<Place> toList(List<dynamic> json) {
    return json.map((e) => Place.fromJson(e)).toList();
  }

  @override
  List<Object?> get props =>
      [id, placeName, address, photos, coordinate, descriptionPlace];
}
