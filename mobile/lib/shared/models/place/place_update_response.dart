import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

import '../models.dart';

part 'place_update_response.g.dart';

@JsonSerializable()
class PlaceUpdateResponse extends Equatable {
  @JsonKey(name: 'new_place')
  final PlaceBrief newPlace;

  const PlaceUpdateResponse({required this.newPlace});

  factory PlaceUpdateResponse.fromJson(Map<String, dynamic> json) => _$PlaceUpdateResponseFromJson(json);

  Map<String, dynamic> toJson() => _$PlaceUpdateResponseToJson(this);

  static List<PlaceUpdateResponse> toList(List<dynamic> json) {
    return json.map((e) => PlaceUpdateResponse.fromJson(e)).toList();
  }

  @override
  List<Object?> get props => [newPlace];

}