import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'map_info_event.dart';

part 'map_info_state.dart';

class MapInfoBloc extends Bloc<MapInfoEvent, MapInfoState> {
  MapInfoBloc() : super(const MapInfoState()) {
    on<MapInfoLoadingEvent>((event, emit) {
      emit(state.copyWith(loading: true));
    });
  }
}
