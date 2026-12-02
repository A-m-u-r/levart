part of 'map_markers_bloc.dart';

abstract class MapMarkersState extends Equatable {
  const MapMarkersState();
}

class MapMarkersInitial extends MapMarkersState {
  @override
  List<Object> get props => [];
}
