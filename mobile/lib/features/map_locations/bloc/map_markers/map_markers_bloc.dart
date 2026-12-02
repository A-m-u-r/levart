import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'map_markers_event.dart';

part 'map_markers_state.dart';

class MapMarkersBloc extends Bloc<MapMarkersEvent, MapMarkersState> {
  MapMarkersBloc() : super(MapMarkersInitial()) {
    on<MapMarkersEvent>((event, emit) {
      // TODO: implement event handler
    });
  }
}
