part of 'map_info_bloc.dart';

abstract class MapInfoEvent extends Equatable {
  const MapInfoEvent();
}

class MapInfoLoadingEvent extends MapInfoEvent {
  @override
  List<Object> get props => [];
}
