import 'package:equatable/equatable.dart';
import 'package:first/shared/models/models.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'map_locations_event.dart';

part 'map_locations_state.dart';

class MapLocationsBloc extends Bloc<MapLocationsEvent, MapLocationsState> {
  MapLocationsBloc() : super(const MapLocationsState()) {
    on<MapLocationChange>((event, emit) {
      emit(MapLocationsState(places: event.places));
    });
  }
}
