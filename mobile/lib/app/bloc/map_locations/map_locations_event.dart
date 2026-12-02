part of 'map_locations_bloc.dart';

abstract class MapLocationsEvent extends Equatable {
  const MapLocationsEvent();
}

class MapLocationChange extends MapLocationsEvent {
  final List<PlaceBrief> places;

  const MapLocationChange({required this.places});

  @override
  List<Object?> get props => [places];
}
