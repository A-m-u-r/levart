part of 'map_locations_bloc.dart';

class MapLocationsState extends Equatable {
  final List<PlaceBrief> places;

  const MapLocationsState({this.places = const []});

  @override
  List<Object?> get props => [places];
}
